#!/usr/bin/env bash
# Builds a debug-signed arm64 APK of the habits app.
# Needs blood, ANDROID_HOME (platform 35, build-tools 35.0.0), ANDROID_NDK_HOME,
# a JDK (keytool) and zip.
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_HOME:?set ANDROID_HOME to your Android SDK}"
tools="$ANDROID_HOME/build-tools/35.0.0"
jar="$ANDROID_HOME/platforms/android-35/android.jar"

blood pkg fetch
rm -rf build
mkdir -p build/lib/arm64-v8a
blood build habits_android.main --release --emit cdylib --target android-arm64 -o build/lib/arm64-v8a/libhabits.so

"$tools/aapt2" compile --dir res -o build/res.zip
"$tools/aapt2" link --manifest AndroidManifest.xml -I "$jar" -o build/unaligned.apk build/res.zip
(cd build && zip -q -0 unaligned.apk lib/arm64-v8a/libhabits.so)
"$tools/zipalign" -P 16 -f 4 build/unaligned.apk build/aligned.apk

# A throwaway test key. Use your own keystore for anything you publish.
keytool -genkeypair -keystore build/debug.keystore -alias debug -keyalg RSA -keysize 2048 \
  -validity 30 -storepass android -keypass android -dname "CN=Debug" >/dev/null 2>&1
"$tools/apksigner" sign --ks build/debug.keystore --ks-key-alias debug \
  --ks-pass pass:android --key-pass pass:android --out build/habits-debug.apk build/aligned.apk
"$tools/apksigner" verify build/habits-debug.apk
echo "Built $(pwd)/build/habits-debug.apk"
