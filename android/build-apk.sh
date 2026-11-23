#!/bin/bash
# Builds the Android app into android/ZikrReminder.apk.
# Run with --install to also install it on a phone connected by USB (USB debugging on).
set -euo pipefail
cd "$(dirname "$0")"

export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home}"
export ANDROID_HOME="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"
ADB="$ANDROID_HOME/platform-tools/adb"

echo "→ Building"
python3 scripts/widget_roles.py >/dev/null   # which widget views get which theme colour
./gradlew --quiet assembleDebug
cp app/build/outputs/apk/debug/app-debug.apk ZikrReminder.apk
echo "✓ Built android/ZikrReminder.apk"

if [ "${1:-}" = "--install" ]; then
    echo "→ Installing on the connected phone"
    "$ADB" install -r ZikrReminder.apk
    "$ADB" shell am start -n app.zikrreminder/.MainActivity >/dev/null
    echo "✓ Installed and opened on your phone"
fi
