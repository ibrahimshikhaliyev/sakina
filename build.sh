#!/bin/bash
# Builds "Sakina.app" into ./build.
# Run with --install to also copy it to /Applications and start it.
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Sakina"
OLD_NAME="Zikr Reminder" # the app's old name; --install replaces it
BUILD="build"
APP="$BUILD/$APP_NAME.app"
ARCH="$(uname -m)"

echo "→ Compiling"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -target "$ARCH-apple-macos13.0" -o "$APP/Contents/MacOS/Sakina" Sources/*.swift

echo "→ Bundling"
cp Resources/Info.plist "$APP/Contents/Info.plist"

# The icon is drawn once and reused, until its drawing code changes.
ICNS="$BUILD/AppIcon.icns"
if [ ! -f "$ICNS" ] || [ scripts/make_icon.swift -nt "$ICNS" ] || [ Sources/Brand.swift -nt "$ICNS" ]; then
    echo "→ Drawing icon"
    ICONSET="$BUILD/AppIcon.iconset"
    rm -rf "$ICONSET" && mkdir -p "$ICONSET"
    swiftc -parse-as-library -target "$ARCH-apple-macos13.0" -o "$BUILD/make_icon" scripts/make_icon.swift Sources/Brand.swift
    "$BUILD/make_icon" "$BUILD/icon_1024.png"
    for s in 16 32 128 256 512; do
        sips -z "$s" "$s" "$BUILD/icon_1024.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
        d=$((s * 2))
        sips -z "$d" "$d" "$BUILD/icon_1024.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
    done
    iconutil -c icns "$ICONSET" -o "$ICNS"
fi
cp "$ICNS" "$APP/Contents/Resources/AppIcon.icns"

echo "→ Signing (ad-hoc, for this Mac)"
codesign --force --sign - "$APP"

echo "✓ Built $APP"

if [ "${1:-}" = "--install" ]; then
    echo "→ Installing to /Applications"
    pkill -x Sakina 2>/dev/null || true
    pkill -x ZikrReminder 2>/dev/null || true
    rm -rf "/Applications/$APP_NAME.app"
    ditto "$APP" "/Applications/$APP_NAME.app"
    if [ -d "/Applications/$OLD_NAME.app" ]; then
        rm -rf "/Applications/$OLD_NAME.app"
        echo "→ Removed the old \"$OLD_NAME.app\" (your counts and settings carry over)."
        echo "  If it started at login, turn on Launch at Login again in the menu."
    fi
    open "/Applications/$APP_NAME.app"
    echo "✓ Installed and running — look for the crescent over water in your menu bar"
fi
