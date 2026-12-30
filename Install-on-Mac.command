#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

echo "⚡ Avengers Pixel Buddy — Mac Installer"
echo "======================================="

if ! command -v swiftc >/dev/null 2>&1; then
  echo ""
  echo "Apple's free Command Line Tools are needed once to compile the native Mac app."
  echo "Launching the installer prompt now — click Install, wait for it to finish, then double-click this file again!"
  xcode-select --install || true
  exit 0
fi

chmod +x "$DIR/mac-swift/build_mac.sh"
"$DIR/mac-swift/build_mac.sh"

echo ""
echo "🎉 Launching HeroBuddy.app! Look for the ⚡ icon in your top Menu Bar!"
open "$DIR/mac-swift/HeroBuddy.app"
