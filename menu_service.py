import os

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.responses import HTMLResponse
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

HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Меню - {club_name}</title>
    <style>
        body {{ background-color: #020617; color: white; font-family: -apple-system, sans-serif; margin: 0; padding: 0; }}
        .header {{ padding: 40px 20px; text-align: center; background: linear-gradient(to bottom, #1e1b4b, #020617); }}
        .club-name {{ font-size: 28px; font-weight: 800; letter-spacing: -1px; margin: 0; }}
        .menu-container {{ padding: 20px; }}
        .category-title {{ color: #8b5cf6; font-size: 14px; font-weight: 700; text-transform: uppercase; letter-spacing: 1px; margin: 30px 0 15px; border-bottom: 1px solid #1e293b; padding-bottom: 5px; }}
        .menu-item {{ background: #0f172a; border: 1px solid #1e293b; border-radius: 12px; padding: 16px; margin-bottom: 12px; display: flex; justify-content: space-between; align-items: center; }}
        .item-info {{ flex: 1; }}
        .item-name {{ font-weight: 600; font-size: 16px; margin-bottom: 4px; }}
        .item-desc {{ color: #94a3b8; font-size: 12px; }}
        .item-price {{ font-weight: 800; color: #8b5cf6; font-size: 16px; margin-left: 15px; white-space: nowrap; }}
        .footer {{ text-align: center; padding: 40px; color: #475569; font-size: 12px; }}
    </style>
</head>
<body>
    <div class="header">
        <h1 class="club-name">{club_name}</h1>
        <p style="color: #94a3b8; margin-top: 8px;">Добро пожаловать!</p>
    </div>
    <div class="menu-container">
        {menu_content}
    </div>
    <div class="footer">
        Powered by Watch The Party
    </div>
</body>
</html>
"""


@app.get("/menu/{club_id}", response_class=HTMLResponse)
async def get_menu(club_id: str):
    club_res = supabase.table("clubs").select("*").eq("id", club_id).single().execute()
    club = club_res.data
    if not club:
        raise HTTPException(status_code=404, detail="Club not found")

    menu_res = supabase.table("menu_items").select("*").eq("club_id", club_id).execute()
    items = menu_res.data or []

    categories: dict[str, list[dict]] = {}
    for item in items:
        cat = item.get("category", "Другое")
        categories.setdefault(cat, []).append(item)

    content = ""
    for cat, cat_items in categories.items():
        content += f'<div class="category-title">{cat}</div>'
        for item in cat_items:
            content += f'''
            <div class="menu-item">
                <div class="item-info">
                    <div class="item-name">{item["name"]}</div>
                    <div class="item-desc">{item.get("description", "") or ""}</div>
                </div>
                <div class="item-price">{item["price"]} ₸</div>
            </div>
            '''

    if not items:
        content = '<p style="text-align: center; color: #475569; margin-top: 40px;">Меню пока пусто</p>'

    return HTML_TEMPLATE.format(club_name=club["name"], menu_content=content)


if __name__ == "__main__":
    host = os.environ.get("MENU_SERVICE_HOST", "0.0.0.0")
    port = int(os.environ.get("MENU_SERVICE_PORT", "8000"))
    uvicorn.run(app, host=host, port=port)
