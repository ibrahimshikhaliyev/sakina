#!/bin/bash
# Builds Sakina, opens it in an iPhone Simulator on one tab and saves a screenshot.
#   ios/scripts/screenshot.sh <output.png> [tab] [language] [simulator name]
#   tab: today (default), adhkar, tasbih, progress, settings · language: en (default), ru, az, tr
#   simulator: "iPhone 17" by default (xcrun simctl list devices available shows the others)
# The app starts with sample counts (-demoData) and without the notification permission prompt.
# Set SCROLL=bottom to see the end of the page, THEME=SAND (or another theme's name) for another theme, and
# EXTRA_ARGS for more launch options (e.g. EXTRA_ARGS="-open zikrList" or "-adhkarSet m"; see LaunchOptions). Set SKIP_BUILD=1 to reuse the last build. Each simulator name gets its own build folder, so several can run at once.
# The widgets' faces: EXTRA_ARGS="-open widgets", and "-open widgets -widgetsFrom prayer" to start the list at one.
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

OUT="${1:?usage: screenshot.sh <output.png> [tab] [language] [simulator]}"
TAB="${2:-today}"
LANG_CODE="${3:-en}"
DEVICE="${4:-iPhone 17}"
DERIVED="build/DerivedData-${DEVICE// /-}"
APP="$DERIVED/Build/Products/Debug-iphonesimulator/Sakina.app"

if [ -z "${SKIP_BUILD:-}" ]; then
  [ -d Sakina.xcodeproj ] || xcodegen -q
  xcodebuild build -project Sakina.xcodeproj -scheme Sakina -destination "platform=iOS Simulator,name=$DEVICE" \
    -derivedDataPath "$DERIVED" -quiet 2>&1 | grep -E "error:|warning: .*Sakina/" || true
  [ -d "$APP" ] || { echo "Build failed" >&2; exit 1; }
fi

xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" >/dev/null
# A fixed time and full bars in the status bar, like App Store screenshots.
xcrun simctl status_bar "$DEVICE" override --time "9:41" --batteryState charged --batteryLevel 100 \
  --cellularBars 4 --wifiBars 3 2>/dev/null || true
xcrun simctl install "$DEVICE" "$APP"
xcrun simctl terminate "$DEVICE" app.zikrreminder 2>/dev/null || true
xcrun simctl launch "$DEVICE" app.zikrreminder -startTab "$TAB" -language "$LANG_CODE" -demoData YES \
  -noPermissionPrompt YES -scroll "${SCROLL:-top}" -theme "${THEME:-NIGHT}" ${EXTRA_ARGS:-} >/dev/null
sleep "${WAIT:-3}"
xcrun simctl io "$DEVICE" screenshot "$OUT" >/dev/null 2>&1
echo "$OUT"
