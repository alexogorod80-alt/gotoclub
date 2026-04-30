#!/bin/bash
set -euo pipefail

# Load environment variables from .env (must contain SUPABASE_URL, SUPABASE_ANON_KEY).
if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  source .env
  set +a
else
  echo "❌ .env file not found. Copy .env.example to .env and fill in your Supabase credentials."
  exit 1
fi

if [ -z "${SUPABASE_URL:-}" ] || [ -z "${SUPABASE_ANON_KEY:-}" ]; then
  echo "❌ SUPABASE_URL and SUPABASE_ANON_KEY must be set in .env"
  exit 1
fi

# 1. Determine IP for QR codes (Tailscale or local).
LOCAL_IP=$(tailscale ip -4 2>/dev/null || ipconfig getifaddr en0 2>/dev/null || hostname -I 2>/dev/null | awk '{print $1}' || echo "localhost")
echo "📍 IP for QR menu: $LOCAL_IP"

# 2. Start the FastAPI menu service in the background.
echo "🚀 Starting FastAPI menu service on port ${MENU_SERVICE_PORT:-8000}..."
python3 menu_service.py > menu_service.log 2>&1 &
BACKEND_PID=$!
trap "kill $BACKEND_PID 2>/dev/null || true" EXIT

# 3. Run the Flutter app, injecting Supabase credentials at build time.
echo "📱 Starting Flutter Web on port 53428..."
flutter run -d chrome --web-port 53428 \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"
