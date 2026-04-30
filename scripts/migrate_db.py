"""Apply incremental DB migrations directly via SQLAlchemy.

Reads connection string from `SUPABASE_DB_URL` env var (or .env file).
Prefer `supabase db push` for managed migrations; this script exists for
ad-hoc patches when the Supabase CLI is unavailable.
"""

import os
import sys

from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()

DB_URL = os.environ.get("SUPABASE_DB_URL")
if not DB_URL:
    sys.exit(
        "SUPABASE_DB_URL is not set. Add it to .env (see .env.example) or "
        "export it before running this script."
    )

engine = create_engine(DB_URL)

sql_commands = [
    "ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS favorite_clubs text[] DEFAULT '{}';",
    "ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS favorite_menu_items text[] DEFAULT '{}';",
    "ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id);",
    "ALTER TABLE public.orders ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id);",
    "ALTER TABLE public.orders ADD COLUMN IF NOT EXISTS booking_id uuid REFERENCES public.bookings(id);",
    "ALTER TABLE public.waiter_calls DROP CONSTRAINT IF EXISTS waiter_calls_club_id_fkey;",
    "ALTER TABLE public.waiter_calls ADD CONSTRAINT waiter_calls_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.clubs(id);",
]

print("Starting DB migration...")
try:
    with engine.connect() as conn:
        for cmd in sql_commands:
            print(f"Executing: {cmd}")
            conn.execute(text(cmd))
            conn.commit()
    print("Migration successful.")
except Exception as e:
    print(f"Error: {e}")
    sys.exit(1)
