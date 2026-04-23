from sqlalchemy import create_engine, text
import sys

# Connection string provided by user
DB_URL = "postgresql://postgres:Sc3btyKXRFfRN4lY@db.oawtartmkecoboyjcmqb.supabase.co:5432/postgres"

engine = create_engine(DB_URL)

sql_commands = [
    # 1. Profiles: add favorite_clubs and favorite_menu_items
    "ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS favorite_clubs text[] DEFAULT '{}';",
    "ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS favorite_menu_items text[] DEFAULT '{}';",
    
    # 2. Bookings: add user_id
    "ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id);",
    
    # 3. Orders: add user_id and booking_id
    "ALTER TABLE public.orders ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id);",
    "ALTER TABLE public.orders ADD COLUMN IF NOT EXISTS booking_id uuid REFERENCES public.bookings(id);",
    
    # 4. Waiter Calls: ensure club_id FK
    "ALTER TABLE public.waiter_calls DROP CONSTRAINT IF EXISTS waiter_calls_club_id_fkey;",
    "ALTER TABLE public.waiter_calls ADD CONSTRAINT waiter_calls_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.clubs(id);"
]

print("Starting DB migration...")
try:
    with engine.connect() as conn:
        for cmd in sql_commands:
            print(f"Executing: {cmd}")
            conn.execute(text(cmd))
            # SQLAlchemy 2.0+ uses autocommit-like behavior in connect() with context manager
            # but we can explicitly commit if needed depending on version.
            conn.commit()
    print("Migration successful.")
except Exception as e:
    print(f"Error: {e}")
    sys.exit(1)
