#!/bin/bash
# Builds "Zikr Reminder.app" into ./build.
# Run with --install to also copy it to /Applications and start it.
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Zikr Reminder"
BUILD="build"
APP="$BUILD/$APP_NAME.app"
ARCH="$(uname -m)"

echo "→ Compiling"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -target "$ARCH-apple-macos13.0" -o "$APP/Contents/MacOS/ZikrReminder" Sources/*.swift

echo "→ Bundling"
cp Resources/Info.plist "$APP/Contents/Info.plist"

if [ ! -f "$BUILD/AppIcon.icns" ]; then
    echo "→ Drawing icon"
    ICONSET="$BUILD/AppIcon.iconset"
    rm -rf "$ICONSET" && mkdir -p "$ICONSET"
    swift scripts/make_icon.swift "$BUILD/icon_1024.png"
    for s in 16 32 128 256 512; do
        sips -z "$s" "$s" "$BUILD/icon_1024.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
        d=$((s * 2))
        sips -z "$d" "$d" "$BUILD/icon_1024.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
    done
    iconutil -c icns "$ICONSET" -o "$BUILD/AppIcon.icns"
fi
cp "$BUILD/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

echo "→ Signing (ad-hoc, for this Mac)"
codesign --force --sign - "$APP"

echo "✓ Built $APP"

if [ "${1:-}" = "--install" ]; then
    echo "→ Installing to /Applications"
    pkill -x ZikrReminder 2>/dev/null || true
    rm -rf "/Applications/$APP_NAME.app"
    ditto "$APP" "/Applications/$APP_NAME.app"
    open "/Applications/$APP_NAME.app"
    echo "✓ Installed and running — look for the moon in your menu bar"
fi
