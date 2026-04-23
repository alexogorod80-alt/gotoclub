#!/bin/bash

# 1. Определяем IP для QR-кодов (Tailscale или локальный)
LOCAL_IP=$(tailscale ip -4 2>/dev/null || ipconfig getifaddr en0 || echo "localhost")
echo "📍 Ваш IP для QR-меню: $LOCAL_IP"

# 2. Запуск FastAPI бэкэнда в фоне
echo "🚀 Запуск FastAPI сервиса меню на порту 8000..."
python3 menu_service.py > menu_service.log 2>&1 &
BACKEND_PID=$!

# 3. Запуск Flutter приложения с передачей IP через переменную окружения (опционально)
# Но для простоты мы захардкодили в диалоге. 
# Если нужно менять динамически, можно передать через --dart-define
echo "📱 Запуск Flutter Web на порту 53428..."
flutter run -d chrome --web-port 53428

# 4. Убийство бэкэнда при закрытии флаттера
trap "kill $BACKEND_PID" EXIT
