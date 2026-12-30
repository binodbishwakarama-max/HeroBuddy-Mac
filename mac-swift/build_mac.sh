#!/usr/bin/env bash
set -euo pipefail

# Native Swift + AppKit build script for macOS (requires only Apple's free xcode-select --install)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APP_NAME="HeroBuddy"
APP_BUNDLE="$SCRIPT_DIR/${APP_NAME}.app"
CONTENTS="$APP_BUNDLE/Contents"

echo "⚡ Building native macOS app: ${APP_NAME}.app ..."
rm -rf "$APP_BUNDLE"
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources"

swiftc -O \
  -framework AppKit \
  -framework CoreGraphics \
  "$SCRIPT_DIR/SpriteLoader.swift" \
  "$SCRIPT_DIR/SoundSynth.swift" \
  "$SCRIPT_DIR/ReminderEngine.swift" \
  "$SCRIPT_DIR/BuddyApp.swift" \
  -o "$CONTENTS/MacOS/$APP_NAME"

cat > "$CONTENTS/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>HeroBuddy</string>
  <key>CFBundleIdentifier</key><string>com.herobuddy.mac</string>
  <key>CFBundleName</key><string>HeroBuddy</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

# Bundle all pixel art packs inside Resources/
for pack in pixel pixel_thor pixel_iron pixel_spidey pixel_cap pixel_hulk pixel_widow pixel_hawkeye pixel_panther pixel_scarlet pixel_strange pixel_doom; do
  if [ -d "$ROOT_DIR/$pack" ]; then
    cp -R "$ROOT_DIR/$pack" "$CONTENTS/Resources/$pack"
  fi
done

echo "✅ Built: $APP_BUNDLE"

# Package shareable zip with HOW TO OPEN.txt (Step 7 of Aevy TV guide)
DIST_DIR="$SCRIPT_DIR/dist"
rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"
cp -R "$APP_BUNDLE" "$DIST_DIR/"
cp "$SCRIPT_DIR/HOW TO OPEN.txt" "$DIST_DIR/"
(cd "$DIST_DIR" && zip -qr "../${APP_NAME}-Mac.zip" "${APP_NAME}.app" "HOW TO OPEN.txt")
echo "📦 Shareable zip ready: $SCRIPT_DIR/${APP_NAME}-Mac.zip"
echo "👉 Run now: open \"$APP_BUNDLE\""
