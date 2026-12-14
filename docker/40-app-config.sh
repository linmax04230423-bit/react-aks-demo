#!/bin/sh
# Writes config.js from the pod's environment variables, so one image works in every environment.
# A static React app can't read process.env at runtime the way checkout's Next.js server does.
set -e

esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

if [ -n "$DEMO_SECRET" ]; then SECRET_SET=true; else SECRET_SET=false; fi

cat > /usr/share/nginx/html/config.js <<CONFIG
window.APP_CONFIG = {
  APP_ENV: "$(esc "$APP_ENV")",
  API_BASE_PATH: "$(esc "$API_BASE_PATH")",
  GREETING: "$(esc "$GREETING")",
  BUILD_ID: "$(esc "$BUILD_ID")",
  SECRET_SET: $SECRET_SET
};
CONFIG

echo "config.js written for APP_ENV=$APP_ENV"
