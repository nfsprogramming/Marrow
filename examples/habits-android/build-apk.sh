#!/usr/bin/env bash
# Builds a signed arm64 APK of the habits app.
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

# Android installs an update only if it is signed with the same key as before.
# Set SIGNING_KEYSTORE (a file with a key named "release") and SIGNING_PASSWORD
# to use your own. Without them, a throwaway test key is made for this build.
umask 077
if [ -n "${SIGNING_KEYSTORE:-}" ]; then
  : "${SIGNING_PASSWORD:?set SIGNING_PASSWORD for SIGNING_KEYSTORE}"
  keystore="$SIGNING_KEYSTORE" alias=release
else
  echo "Warning: SIGNING_KEYSTORE not set; signing with a throwaway debug key." >&2
  keystore=build/debug.keystore alias=debug
  export SIGNING_PASSWORD="${DEBUG_KEYSTORE_PASSWORD:-android}"
  keytool -genkeypair -keystore "$keystore" -alias "$alias" -keyalg RSA -keysize 2048 \
    -validity 30 -storepass:env SIGNING_PASSWORD -keypass:env SIGNING_PASSWORD -dname "CN=Debug" >/dev/null
fi
"$tools/apksigner" sign --ks "$keystore" --ks-key-alias "$alias" \
  --ks-pass env:SIGNING_PASSWORD --key-pass env:SIGNING_PASSWORD --out build/habits-debug.apk build/aligned.apk
"$tools/apksigner" verify build/habits-debug.apk
echo "Built $(pwd)/build/habits-debug.apk"
