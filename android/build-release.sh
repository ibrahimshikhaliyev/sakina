#!/bin/bash
# Builds the signed release APK for Huawei AppGallery and Samsung Galaxy Store into android/Sakina-<version>.apk.
# Needs your release key: android/keystore.properties (see docs/PUBLISHING.md). F-Droid doesn't need this script;
# it builds the app from the code itself.
set -euo pipefail
cd "$(dirname "$0")"

export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home}"
export ANDROID_HOME="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"

if [ ! -f keystore.properties ]; then
    echo "✗ android/keystore.properties is missing: create your release key first (docs/PUBLISHING.md, step 1)." >&2
    exit 1
fi

VERSION="$(sed -n 's/.*versionName = "\(.*\)".*/\1/p' app/build.gradle.kts)"
OUT="Sakina-$VERSION.apk"

echo "→ Building Sakina $VERSION (release)"
python3 scripts/widget_roles.py >/dev/null   # which widget views get which theme colour
./gradlew --quiet assembleRelease
cp app/build/outputs/apk/release/app-release.apk "$OUT"

echo "→ Checking the signature"
BUILD_TOOLS="$(ls -d "$ANDROID_HOME"/build-tools/* | tail -1)"
"$BUILD_TOOLS/apksigner" verify --print-certs "$OUT" | grep "certificate SHA-256"

echo "✓ Built android/$OUT: upload this file to AppGallery and Galaxy Store"
