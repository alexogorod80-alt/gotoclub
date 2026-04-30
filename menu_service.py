import os

from dotenv import load_dotenv
from fastapi import FastAPI, Form, HTTPException, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from supabase import Client, create_client
import uvicorn

load_dotenv()

SUPABASE_URL = os.environ.get("SUPABASE_URL")
SUPABASE_KEY = os.environ.get("SUPABASE_ANON_KEY") or os.environ.get("SUPABASE_KEY")

if not SUPABASE_URL or not SUPABASE_KEY:
    raise RuntimeError(
        "SUPABASE_URL and SUPABASE_ANON_KEY must be set in environment or .env file. "
        "See .env.example."
    )

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

app = FastAPI(title="Watch The Party — QR Menu")

PAGE_TEMPLATE = """
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Меню — {club_name}</title>
    <style>
        * {{ box-sizing: border-box; }}
        body {{ background-color: #020617; color: white; font-family: -apple-system, sans-serif; margin: 0; padding: 0; }}
        .header {{ padding: 40px 20px 24px; text-align: center; background: linear-gradient(to bottom, #3B0F73, #020617); }}
        .club-name {{ font-size: 32px; font-weight: 900; letter-spacing: -1.5px; margin: 0; text-transform: uppercase; }}
        .club-sub {{ color: #94A3B8; margin-top: 8px; font-size: 13px; letter-spacing: 1.4px; text-transform: uppercase; }}
        .table-bar {{ background: #0F172A; border-bottom: 1px solid #1E293B; padding: 14px 20px; position: sticky; top: 0; z-index: 5; display: flex; align-items: center; gap: 12px; }}
        .table-bar label {{ color: #94A3B8; font-size: 12px; letter-spacing: 1.4px; text-transform: uppercase; font-weight: 700; }}
        .table-bar input {{ background: #020617; border: 1px solid #1E293B; color: white; padding: 8px 12px; border-radius: 8px; font-size: 16px; width: 80px; font-weight: 700; }}
        .table-bar input:focus {{ outline: 2px solid #7C3AED; }}
        .menu-container {{ padding: 20px; padding-bottom: 80px; }}
        .category-title {{ color: #8b5cf6; font-size: 12px; font-weight: 800; text-transform: uppercase; letter-spacing: 1.5px; margin: 28px 0 12px; }}
        .menu-item {{ background: #0F172A; border: 1px solid #1E293B; border-radius: 14px; padding: 16px; margin-bottom: 10px; display: flex; justify-content: space-between; align-items: center; gap: 12px; }}
        .item-info {{ flex: 1; min-width: 0; }}
        .item-name {{ font-weight: 700; font-size: 16px; margin-bottom: 4px; }}
        .item-desc {{ color: #94A3B8; font-size: 12px; line-height: 1.4; }}
        .item-price {{ font-weight: 900; color: #fff; font-size: 16px; white-space: nowrap; }}
        .order-btn {{ background: #7C3AED; color: white; border: none; padding: 10px 14px; border-radius: 999px; font-weight: 800; font-size: 12px; letter-spacing: 0.5px; cursor: pointer; text-transform: uppercase; }}
        .order-btn:hover {{ background: #6D28D9; }}
        .order-btn:disabled {{ opacity: 0.4; cursor: not-allowed; }}
        .item-actions {{ display: flex; flex-direction: column; align-items: flex-end; gap: 8px; }}
        .footer {{ text-align: center; padding: 30px; color: #475569; font-size: 11px; letter-spacing: 1.2px; text-transform: uppercase; }}
        .banner {{ position: fixed; top: 80px; left: 50%; transform: translateX(-50%); background: #10B981; color: white; padding: 12px 20px; border-radius: 12px; font-weight: 700; font-size: 14px; z-index: 10; box-shadow: 0 8px 24px rgba(16, 185, 129, 0.3); }}
        .banner.error {{ background: #F43F5E; box-shadow: 0 8px 24px rgba(244, 63, 94, 0.3); }}
        form {{ display: contents; }}
    </style>
</head>
<body>
    <div class="header">
        <h1 class="club-name">{club_name}</h1>
        <p class="club-sub">Меню заведения</p>
    </div>

    {banner}

    <form id="orderForm" method="post" action="/order">
        <input type="hidden" name="club_id" value="{club_id}">
        <input type="hidden" name="item_id" id="hidden_item">
        <div class="table-bar">
            <label for="table_input">Стол №</label>
            <input id="table_input" name="table_number" type="number" min="1" max="200" inputmode="numeric"
                   placeholder="—" value="{table_value}" required>
            <span style="font-size: 11px; color: #475569;">укажите ваш стол перед заказом</span>
        </div>
    </form>

    <div class="menu-container">
        {menu_content}
    </div>

    <div class="footer">Powered by Watch The Party</div>

    <script>
        function placeOrder(itemId) {{
            var table = document.getElementById('table_input').value;
            if (!table) {{
                document.getElementById('table_input').focus();
                return;
            }}
            document.getElementById('hidden_item').value = itemId;
            document.getElementById('orderForm').submit();
        }}
    </script>
</body>
</html>
"""


def _render_banner(message: str | None, kind: str = "ok") -> str:
    if not message:
        return ""
    cls = "banner" if kind == "ok" else "banner error"
    return f'<div class="{cls}">{message}</div>'


@app.get("/menu/{club_id}", response_class=HTMLResponse)
async def get_menu(
    club_id: str,
    request: Request,
    table: str | None = None,
    ok: str | None = None,
    err: str | None = None,
):
    club_res = supabase.table("clubs").select("*").eq("id", club_id).single().execute()
    club = club_res.data
    if not club:
        raise HTTPException(status_code=404, detail="Club not found")

    menu_res = (
        supabase.table("menu_items").select("*").eq("club_id", club_id).execute()
    )
    items = menu_res.data or []

    categories: dict[str, list[dict]] = {}
    for item in items:
        cat = item.get("category", "Другое")
        categories.setdefault(cat, []).append(item)

    content = ""
    for cat, cat_items in categories.items():
        content += f'<div class="category-title">{cat}</div>'
        for item in cat_items:
            desc = item.get("description") or ""
            content += f"""
            <div class="menu-item">
                <div class="item-info">
                    <div class="item-name">{item["name"]}</div>
                    <div class="item-desc">{desc}</div>
                </div>
                <div class="item-actions">
                    <div class="item-price">{item["price"]} ₸</div>
                    <button type="button" class="order-btn" onclick="placeOrder('{item["id"]}')">Заказать</button>
                </div>
            </div>
            """

    if not items:
        content = '<p style="text-align: center; color: #475569; margin-top: 40px;">Меню пока пусто</p>'

    banner = ""
    if ok:
        banner = _render_banner(f"Заказ принят: {ok}")
    elif err:
        banner = _render_banner(err, kind="err")

    return PAGE_TEMPLATE.format(
        club_name=club["name"],
        club_id=club_id,
        menu_content=content,
        banner=banner,
        table_value=table or "",
    )


@app.post("/order")
async def place_order(
    club_id: str = Form(...),
    item_id: str = Form(...),
    table_number: int = Form(...),
):
    item_res = (
        supabase.table("menu_items").select("*").eq("id", item_id).single().execute()
    )
    item = item_res.data
    if not item:
        return RedirectResponse(
            url=f"/menu/{club_id}?err=Позиция не найдена&table={table_number}",
            status_code=303,
        )

    booking_id = None
    try:
        booking_res = (
            supabase.table("bookings")
            .select("id")
            .eq("club_id", club_id)
            .eq("table_number", table_number)
            .eq("status", "active")
            .maybeSingle()
            .execute()
        )
        if booking_res.data:
            booking_id = booking_res.data["id"]
    except Exception:
        booking_id = None

    supabase.table("orders").insert(
        {
            "club_id": club_id,
            "booking_id": booking_id,
            "table_number": table_number,
            "item_name": item["name"],
            "price": item["price"],
        }
    ).execute()

    return RedirectResponse(
        url=f"/menu/{club_id}?ok={item['name']} → стол {table_number}&table={table_number}",
        status_code=303,
    )


if __name__ == "__main__":
    host = os.environ.get("MENU_SERVICE_HOST", "0.0.0.0")
    port = int(os.environ.get("MENU_SERVICE_PORT", "8000"))
    uvicorn.run(app, host=host, port=port)
