# bloodyfanguikit

A mobile-style UI toolkit and versioned state persistence library for [Blood](https://github.com/anomalyco/blood) apps (`v0.9.0`).

It includes a shared multi-habit example app (desktop and Android), a standalone water tracker example, and a generator script (`new-app.sh`) for scaffolding new apps.

## Features

### UI & Navigation

| File | Exports | What it provides |
|---|---|---|
| `layout.blood` | `TOUCH`, `palette`, `screen`, `content`, `app_bar`, `back_bar`, `bottom_nav` | `48.0` pt minimum touch target constant, light/dark theme lookup, full-screen container, scrolling content area, top bars (with or without Back), bottom tab bar |
| `controls.blood` | `Tone`, `button`, `confirm_panel`, `segmented` | `48.0` pt tall buttons (`Primary`, `Secondary`, `Ghost`; short labels `< 3` bytes get `56.0` pt fixed width), thumb-reachable confirmation panel, equal-width segmented choice row |
| `liquid.blood` | `liquid_gauge` | A round vessel with two moving waves. The level springs to its new value and the surface settles with it |
| `widgets.blood` | `section`, `stat`, `fraction`, `goal_bar`, `action`, `list_row`, `stepper`, `safe_area`, `progress_card`, `empty_state`, `group` | Titled card section, large numeric readout, clamped goal ratio, full-width primary action button, list row with right button, `-/+` stepper, system bar safe-area wrapper |
| `stats.blood` | `days_met`, `streak`, `best`, `bar_chart`, `bar_chart_each`, `days_met_each`, `streak_each` | Goal completion count, current trailing streak, max value, bar chart for the newest 7 entries |
| `nav.blood` | `Nav` (`tab`, `stack`), `select`, `push`, `back`, `current` | JSON-serializable bottom tab and screen stack state |

For switches, dialogs, sliders, toasts, and other standard controls, use `ui.kit` directly (for example, `examples/habits-core/app.blood` uses `ui.kit.switch` for the theme toggle).

### Versioned State Persistence (`state.blood`)

| Function / Type | What it does |
|---|---|
| `Loaded<T>` | Result enum: `.Missing`, `.Ok(T)`, `.OtherVersion(Old)`, `.Corrupt` |
| `Old` | Holds `version: u64` and raw `json: str` when a save's schema version differs |
| `pack(value, version)` / `unpack<T>(data, version)` | Serializes/deserializes the `bfui1\n<version>\n<json>` format without file access |
| `save(path, value, version)` | Writes `<path>.tmp`, then renames it over `path` |
| `load<T>(path, version)` | Reads a save file; returns `.Missing` if absent |
| `snapshot(value, version, mut out)` | Writes packed bytes into a buffer for Android's `blood_android_snapshot` (returns required length; leaves `out` untouched if too small) |
| `restore<T>(bytes, version)` | Reads bytes written by `snapshot` for Android's `blood_android_open` (empty slice returns `.Missing`) |

`T` must derive `std.Json`. Bump `version` when changing the shape of `T` in an incompatible way.

### Example Apps & Scaffolding

- **`examples/habits-core`**: Shared screens, state machine, persistence (`habits.bfui`), and habit tracking for Water (`glasses`), Exercise (`minutes`), and Reading (`pages`), with a daily status/streak line on Today and history listing the newest 30 days.
- **`examples/habits`**: Desktop entry point (`360 x 640` window).
- **`examples/habits-android`**: Android `NativeActivity` entry point (`com.nfsprogramming.bloodyfang.habits`, `minSdkVersion 28`, `targetSdkVersion 35`, Vulkan required) with an adaptive launcher icon (`res/`) and vendored Blood Android host C code.
- **`examples/water`**: Minimal desktop water tracker (`400 x 520` window) saving to `water.bfui`.
- **`new-app.sh`**: Scaffolds `examples/<name>-core`, `examples/<name>`, and `examples/<name>-android` from `templates/` and `examples/habits*`.

## Tech Stack

- **Language & Runtime**: Blood `0.0.26` (`workspace.blood`)
- **Blood Packages**: `ui`, `ui.tokens`, `ui.android` (Android example) — pinned in `package.lock`
- **Capabilities**: `caps: [.Fs]` (file access for `save`/`load`); depends on `ui` which requires `allow_ffi: true` and `allow_callbacks: ["blood_ui_live_relayout_cb"]`
- **Android Host**: C (`-std=c23`), Vulkan, `NativeActivity` (no Java/Kotlin code; `android:hasCode="false"`)
- **CI**: GitHub Actions (`.github/workflows/apk.yml`) on `ubuntu-24.04`

## Prerequisites

- [Blood](https://github.com/anomalyco/blood) `0.0.26` and Clang 16 or newer
- For desktop windows on Linux: Clang 19+, a Vulkan driver, `wgpu-native` v29, and the desktop development packages listed in Blood's README
- For building the Android APK (`examples/habits-android/build-apk.sh`):
  - `bash` and `zip`
  - JDK (`keytool`)
  - Android SDK with `platforms;android-35` and `build-tools;35.0.0` (`ANDROID_HOME`)
  - Android NDK (`ANDROID_NDK_HOME`)

## Installation

Add these entries to your app's `package.blood`, then run `blood pkg lock`:

```blood
deps: [
    Dep {
        name: "bloodyfanguikit"
        source: .Git { url: "https://github.com/nfsprogramming/bloodyfanguikit-by-BLOOD", branch: "main" }
        caps: [.Fs]
    },
    Dep { name: "ui.tokens", source: .Blood },
    Dep {
        name: "ui"
        source: .Blood
        allow_ffi: true
        allow_callbacks: ["blood_ui_live_relayout_cb"]
    },
]
```

## Usage

### Saving and Loading State

```rust
@derive(std.Json) struct State { ml: u64 }

bloodyfanguikit.save("state.bfui", state, 1)?

match bloodyfanguikit.load<State>("state.bfui", 1)? {
    .Missing => start_fresh()
    .Ok(state) => resume(state)
    .OtherVersion(old) => migrate(old.version, old.json)
    .Corrupt => report()
}
```

### Creating a New App

```sh
./new-app.sh notes com.yourname.notes
blood pkg lock && blood test
```

This creates `examples/notes-core`, `examples/notes` (desktop), and `examples/notes-android`. The Android package id argument is optional (defaults to `com.example.<name>`).

### Running the Examples

```sh
blood run habits.main
blood run water.main
```

Saves (`habits.bfui`, `water.bfui`) are written to the current working directory on desktop, or the app's private data directory on Android.

## Project Structure

```text
.github/workflows/apk.yml    CI: lock, check, test, build Habits APK, test new-app.sh
*.blood                      Toolkit modules (controls, layout, nav, state, stats, widgets)
*_tests.blood                Toolkit unit tests
package.blood / package.lock Root package manifest and pinned lockfile
workspace.blood              Workspace members and pinned Blood toolchain (0.0.26)
new-app.sh                   Generator for new core/desktop/Android apps in examples/
templates/                   Templates used by new-app.sh
examples/
  habits-core/               Shared Habits app logic, screens, persistence, and tests
  habits/                    Desktop entry point for Habits
  habits-android/            Android NativeActivity entry point, manifest, icon (res/), build-apk.sh, vendored Blood host C files
  water/                     Standalone desktop water tracker example with saving
```

## Testing & Build

```sh
blood pkg lock
blood check
blood test
blood lint
```

To build the debug-signed `arm64-v8a` Habits APK:

```sh
export ANDROID_HOME=/path/to/android-sdk
export ANDROID_NDK_HOME=/path/to/android-ndk
./examples/habits-android/build-apk.sh
```

Output: `examples/habits-android/build/habits-debug.apk`.

## New Days

On Android, the habits app reads the local date when it opens or returns to the screen. On a new date it stores each count and starts again, and records missed days as zero (up to 60). History shows the date of each day stored this way. On desktop you end the day yourself.

## Backup and Restore

On Android, Settings has **Copy backup** and **Restore from clipboard**. Copy the backup, paste it into a note, and before restoring, copy that whole text again. Restoring replaces everything in the app. The backup is plain text and is not encrypted.

## Screenshots

[`examples/screenshots`](examples/screenshots) renders the screens to PNG files, so layout problems can be seen without a phone.

The screenshot tool also writes `frame-*.png`: 60 frames, 25 a second, of the gauge filling.

## Motion

The gauge, history bars, buttons and screen changes animate with springs. With the system's reduced-motion preference, springs jump straight to their value. The motion has been checked in headless renders only, not on a phone.

## Signing Android Builds

Android installs a new APK over an old one only if both are signed with the same key. By default, each build generates a throwaway test key (`debug`), so updating requires uninstalling first (which deletes app-private data).

To keep one signing key across builds, create it once on your computer (needs a JDK):

```sh
keytool -genkeypair -keystore release.keystore -alias release -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Me"
base64 -w0 release.keystore > release.txt
```

On Windows PowerShell, encode the keystore with:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\release.keystore")) | Set-Content release.txt
```

In GitHub, open **Settings → Secrets and variables → Actions** and add:

- `ANDROID_KEYSTORE_B64`: contents of `release.txt`
- `ANDROID_KEYSTORE_PASSWORD`: the password you chose

Keep `release.keystore` and its password somewhere safe, delete `release.txt`, and never commit either file. For local builds, pass `SIGNING_KEYSTORE=/path/to/release.keystore` and `SIGNING_PASSWORD=...` when running `examples/habits-android/build-apk.sh`.

## Downloads / Releases

The GitHub Actions workflow `.github/workflows/apk.yml` runs on push and manual dispatch, verifies the workspace and `new-app.sh` template, and uploads `habits-debug-apk` as a workflow artifact. Tagged releases of the example APK are published on [GitHub Releases](https://github.com/nfsprogramming/bloodyfanguikit-by-BLOOD/releases).

## Limitations

- `save` writes `<path>.tmp` and renames it over `<path>`, but does not `fsync` to disk, so a power cut may lose the latest write.
- Concurrent writers to the same save path share one temporary file (`<path>.tmp`).
- Saves are unencrypted plaintext (`bfui1` header + version + JSON). Do not store secrets in them.
- By default, `examples/habits-android/build-apk.sh` signs APKs with a throwaway debug keystore generated per build; updating requires uninstalling the previous build first (which clears app-private saved data). See [Signing Android Builds](#signing-android-builds) to keep one key across updates.
- The toolkit targets Blood `0.0.26` on Linux (headless layout tests). `examples/habits-android` has no desktop-window visual verification claimed; `ui.kit` components used directly may have different heights than `bloodyfanguikit.button` (`48.0` pt).
- No notifications, permissions handling, or encryption are included.
- `examples/habits-android/build-apk.sh` and `new-app.sh` are Bash scripts requiring `bash` (and `zip` for APK packaging).

## Contributing

Issues and pull requests are welcome. Run `blood check` and `blood test` with Blood `0.0.26` before submitting changes.

## License

- Toolkit and examples: [MIT License](LICENSE) — Copyright (c) 2026 nfsprogramming.
- Vendored Android host files in `examples/habits-android/android/`: [MIT License](examples/habits-android/android/BLOOD-LICENSE) — Copyright (c) 2026 Anomaly.
