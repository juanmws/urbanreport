#!/bin/zsh
set -e
cd "$(dirname "$0")"

# Ver el id con: flutter devices
IPHONE_ID="${IPHONE_ID:?Define IPHONE_ID con el id de tu iPhone}"

IP=$(ipconfig getifaddr en0 || true)
if [ -z "$IP" ]; then
  echo "La Mac no tiene IP en en0. Conectate a la misma WiFi/hotspot que el iPhone."
  exit 1
fi

echo "API: http://$IP:3000  (el server debe estar corriendo: cd ../api && npm start)"
exec flutter run "$@" -d "$IPHONE_ID" --dart-define=API_BASE_URL="http://$IP:3000"
