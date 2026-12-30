#!/usr/bin/env bash
set -euo pipefail

# Enables or disables HeroBuddy Launch-at-Login via a standard user LaunchAgent plist.
PLIST="$HOME/Library/LaunchAgents/com.herobuddy.mac.plist"
APP_PATH="${2:-/Applications/HeroBuddy.app}"

if [[ "${1:-enable}" == "disable" ]]; then
  launchctl unload "$PLIST" 2>/dev/null || true
  rm -f "$PLIST"
  echo "✅ Disabled HeroBuddy Launch at Login."
  exit 0
fi

if [[ ! -d "$APP_PATH" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
  if [[ -d "$SCRIPT_DIR/HeroBuddy.app" ]]; then
    APP_PATH="$SCRIPT_DIR/HeroBuddy.app"
  fi
fi

mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>com.herobuddy.mac</string>
  <key>ProgramArguments</key>
  <array>
    <string>${APP_PATH}/Contents/MacOS/HeroBuddy</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><false/>
</dict>
</plist>
EOF

echo "✅ Enabled HeroBuddy Launch at Login (${APP_PATH})!"
echo "   To disable anytime: ./enable_autostart.sh disable"
