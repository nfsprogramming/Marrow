#!/usr/bin/env bash
# Creates a new app in examples/: shared screens, a desktop entry and an
# Android project. Usage: ./new-app.sh <name> [android.package.id]
set -euo pipefail
cd "$(dirname "$0")"

name="${1:-}"
id="${2:-com.example.$name}"
if ! [[ "$name" =~ ^[a-z][a-z0-9]{1,30}$ ]]; then
  echo "usage: ./new-app.sh <name> [android.package.id]  (name: lowercase letters and digits)" >&2
  exit 2
fi
if ! [[ "$id" =~ ^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$ ]]; then
  echo "not a valid Android package id: $id" >&2
  exit 2
fi
case "$name" in ui|std|bloodyfanguikit) echo "the name '$name' is taken" >&2; exit 2 ;; esac
core="examples/$name-core" desk="examples/$name" droid="examples/$name-android"
for d in "$core" "$desk" "$droid"; do
  if [ -e "$d" ]; then echo "$d already exists; nothing was changed" >&2; exit 1; fi
done

title="${name^}"
# Turns the habits names in a file into the new app's names.
rename() {
  sed -e "s/com\.nfsprogramming\.bloodyfang\.habits/$id/g" \
      -e "s/habits_core/${name}_core/g" -e "s/habits_android/${name}_android/g" \
      -e "s/libhabits/lib$name/g" -e "s/\bhabits\b/$name/g" -e "s/\bHabits\b/$title/g" "$1" > "$2"
}

mkdir -p "$core" "$desk" "$droid"
rename templates/app.blood.in "$core/app.blood"
rename templates/app_tests.blood.in "$core/app_tests.blood"
rename examples/habits-core/store.blood "$core/store.blood"
rename examples/habits-core/package.blood "$core/package.blood"
rename examples/habits/main.blood "$desk/main.blood"
rename examples/habits/package.blood "$desk/package.blood"
cp -R examples/habits-android/android examples/habits-android/mac examples/habits-android/res examples/habits-android/*.h "$droid/"
for f in main.blood package.blood build-apk.sh AndroidManifest.xml; do
  rename "examples/habits-android/$f" "$droid/$f"
done
sed -i.bak -e 's/versionCode="[0-9]*"/versionCode="1"/' -e 's/versionName="[^"]*"/versionName="0.1.0"/' "$droid/AndroidManifest.xml"
rm "$droid/AndroidManifest.xml.bak"
chmod +x "$droid/build-apk.sh"

echo "Created $core, $desk and $droid"
echo "Next: blood pkg lock && blood test"
echo "Android: $droid/build-apk.sh"
