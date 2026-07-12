#!/bin/bash
# Auto-detect LAN IP and run the Flutter app
LAN_IP=$(ipconfig getifaddr en0 2>/dev/null || ip addr show 2>/dev/null | awk '/inet / && !/127.0.0.1/ {print $2}' | cut -d/ -f1 | head -1)

if [ -z "$LAN_IP" ]; then
  echo "ERROR: Could not detect LAN IP. Is Wi-Fi connected?"
  exit 1
fi

API_URL="http://${LAN_IP}:8001"
echo ">>> Detected LAN IP: $LAN_IP"
echo ">>> API URL: $API_URL"
echo ""

cd "$(dirname "$0")/mobile/flutter_app"
exec flutter run --dart-define=API_BASE_URL="$API_URL" "$@"
