#!/bin/bash
# Try the phone app on this Mac, without a phone: opens a virtual Android phone (emulator) in a window
# with the latest android/ZikrReminder.apk installed and the app open.
#
#   ./try-on-mac.sh           open the virtual phone (or reuse the open one) and install the app
#   ./try-on-mac.sh --build   build the app first, then the same
#
# Close the phone window to stop it. The virtual phone keeps its own data (counts, settings) between runs,
# separate from your real phone.
set -e
cd "$(dirname "$0")"

export ANDROID_HOME="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"
export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home}"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
AVD=zikr_test
IMAGE="system-images;android-36;default;arm64-v8a"

if [ "$1" = "--build" ] || [ ! -f ZikrReminder.apk ]; then
  ./build-apk.sh
fi

# Create the virtual phone the first time (a Pixel 7 with Android 16).
if ! emulator -list-avds | grep -qx "$AVD"; then
  echo "→ Creating the virtual phone (one time, downloads about 1.5 GB)…"
  yes | sdkmanager "emulator" "$IMAGE" >/dev/null
  echo no | avdmanager create avd -n "$AVD" -k "$IMAGE" -d pixel_7
  sed -i '' 's/^hw.keyboard=no/hw.keyboard=yes/; s/^hw.gpu.enabled=no/hw.gpu.enabled=yes/' ~/.android/avd/$AVD.avd/config.ini
fi

if ! adb devices | grep -q "^emulator-"; then
  echo "→ Starting the virtual phone…"
  (nohup emulator -avd "$AVD" -no-boot-anim -gpu auto > "${TMPDIR:-/tmp}/zikr-emulator.log" 2>&1 &)
fi

adb wait-for-device
until [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; do sleep 2; done

echo "→ Installing ZikrReminder.apk…"
adb install -r ZikrReminder.apk > /dev/null
adb shell am start -n app.zikrreminder/.MainActivity > /dev/null
echo "✓ Ready: the app is open in the phone window."
