# bloodyfanguikit

[![BloodPkg](https://bloodpkg.org/badge/nfsprogramming/bloodyfanguikit-by-blood.svg)](https://bloodpkg.org/pkg/nfsprogramming/bloodyfanguikit-by-blood/)

A mobile-style UI toolkit and versioned state persistence library for [Blood](https://github.com/anomalyco/blood) apps (`v0.36.0`).

It includes a shared multi-habit example app (desktop and Android), a standalone water tracker example, a headless screenshot renderer, and a generator script (`new-app.sh`) for scaffolding new apps.

## Features

### Water that follows the phone (0.36.0)

On Android the accelerometer tells the app which way is down, and the water on Today stays level as the phone tilts, with a small swing as it settles. `liquid_gauge_tilted` takes the angle; other hosts can report it through `habits_core.tilt`. The sensor is read only while the app is in front, non-finite readings are ignored, and small hand shake is filtered out.

### Floating look (0.35.0)

Blush `#F6CBD4`, deep wine `#4A0F24` and kelly green `#2DC92A`: rounded cards with soft shadows on a wine or blush screen. `float.blood` provides `wine`, `blush`, `kelly`, `leaf`, `milk`, `stage`, `card_style`, `icon_button`, `fit`, `dock` (two tabs around a raised add button, with a capsule that slides between them), `tilted`, `disc_shape`, `fizz`, and `pips`.

### UI & Navigation

| File | Exports | What it provides |
|---|---|---|
| `layout.blood` | `TOUCH`, `palette`, `screen`, `content`, `app_bar`, `app_bar_noted`, `app_bar_iconed`, `back_bar`, `bottom_nav`, `bottom_nav_tinted` | `48.0` pt minimum touch target constant, light/dark theme lookup, full-screen container, scrolling content area, top bars (with or without Back), bottom tab bar |
| `controls.blood` | `Tone`, `button`, `lead`, `lead_tinted`, `minor`, `segmented`, `segmented_tinted`, `confirm_panel`, `confirm_panel_tinted` | Buttons at least `48.0` pt tall (`Primary`, `Secondary`, `Ghost`), a taller main button, narrow-sided buttons for a row of lesser actions, a segmented choice on a shared track, and a confirmation sheet that rises from the bottom. `_tinted` versions take their own colour |
| `float.blood` | `wine`, `blush`, `kelly`, `leaf`, `milk`, `stage`, `card_style`, `icon_button`, `fit`, `dock`, `tilted`, `disc_shape`, `fizz`, `pips` | Floating blush/wine/kelly palette, rounded shadow cards, icon buttons, viewport scaler, floating bottom dock, tilted cards, and goal pips |
| `icons.blood` | `Glyph`, `icon_badge` | Round badges with drawn `Drop`, `Dumbbell`, `Book`, `Star`, `Gear`, `Home`, and `Bars` glyphs |
| `liquid.blood` | `liquid_gauge`, `liquid_gauge_tinted`, `liquid_gauge_tilted`, `liquid_indicator`, `progress_strip` | A round vessel with two moving waves. The level springs to its new value and the surface settles with it. Reaching the goal sends a ripple and confetti, and bubbles rise while it moves. The indicator is a drop that stretches as it slides to the chosen segment. `bottom_nav` uses it too |
| `widgets.blood` | `section`, `group`, `stat`, `stat_tiles`, `fraction`, `goal_bar`, `log_row`, `action`, `list_row`, `stepper`, `big_stepper`, `big_stepper_bounded`, `progress_card`, `empty_state`, `safe_area`, `badge_grid`, `compare_card`, `change_text`, `ring_card` | Titled cards, large readouts and side-by-side number tiles, progress rows, the main action button, list rows, `-/+` steppers, an empty screen message, a system bar safe-area wrapper, milestone badges, week-on-week comparison cards, and ring cards |
| `stats.blood` | `days_met`, `streak`, `best`, `bar_chart`, `bar_chart_each`, `bar_chart_tinted`, `days_met_each`, `streak_each`, `short_count`, `heat_grid`, `week_dots`, `trend_line`, `longest_streak_each` | Goal completion count, current trailing streak, longest streak, max value, bar chart for the newest 7 entries, 35-day heat grid, 7-day dot strip, and 30-day trend line |
| `nav.blood` | `Nav` (`tab`, `stack`), `select`, `push`, `back`, `current` | JSON-serializable bottom tab and screen stack state |

For switches, dialogs, sliders, toasts, and other standard controls, use `ui.kit` directly.

### Versioned State Persistence (`state.blood`)

| Function / Type | What it does |
|---|---|
| `Loaded<T>` | Result enum: `.Missing`, `.Ok(T)`, `.OtherVersion(Old)`, `.Corrupt` |
| `Old` | Holds `version: u64` and raw `json: str` when a save's schema version differs |
| `pack(value, version)` / `unpack<T>(data, version)` | Serializes/deserializes the `bfui1\n<version>\n<json>` format without file access (payloads over 1 MiB return `.Corrupt`) |
| `save(path, value, version)` | Writes `<path>.tmp`, then renames it over `path` |
| `load<T>(path, version)` | Reads a save file; returns `.Missing` if absent |
| `snapshot(value, version, mut out)` | Writes packed bytes into a buffer for Android's `blood_android_snapshot` (returns required length; leaves `out` untouched if too small) |
| `restore<T>(bytes, version)` | Reads bytes written by `snapshot` for Android's `blood_android_open` (empty slice returns `.Missing`; payloads over 1 MiB return `.Corrupt`) |

`T` must derive `std.Json`. Bump `version` when changing the shape of `T` in an incompatible way.

### Example Apps & Scaffolding

- **`examples/habits-core`**: Shared screens, state machine, persistence (`habits.bfui`), backup validation, and habit tracking for Water (`glasses`), Exercise (`minutes`), and Reading (`pages`). Overview shows all three as progress rings with quick-add and 7-day dots. Today shows a liquid gauge, tilt support, progress pips, streak, and best. History shows totals, a 7-day bar chart, week-on-week comparison (after 14 saved days), trend line, 35-day heat grid, milestone badges, and the newest 30 days.
- **`examples/habits`**: Desktop entry point (`360 x 640` window).
- **`examples/habits-android`**: Android `NativeActivity` entry point (`com.nfsprogramming.bloodyfang.habits`, `minSdkVersion 28`, `targetSdkVersion 35`, Vulkan required, backups disabled via `android:allowBackup="false"` and `res/xml/data_extraction_rules.xml`) with an adaptive launcher icon (`res/`) and vendored Blood Android host C code.
- **`examples/water`**: Minimal desktop water tracker (`400 x 520` window) saving to `water.bfui`.
- **`examples/screenshots`**: Headless Linux renderer producing screen PNGs and 75 motion frames.
- **`new-app.sh`**: Scaffolds `examples/<name>-core`, `examples/<name>`, and `examples/<name>-android` from `templates/` and `examples/habits*`.

## Tech Stack

- **Language & Runtime**: Blood `0.0.26` (`workspace.blood`)
- **Blood Packages**: `ui`, `ui.tokens`, `motion`, `ui.android` (Android example) — pinned in `package.lock` with `blake3:` hashes
- **Capabilities**: `caps: [.Fs]` (file access for `save`/`load`); depends on `ui` which requires `allow_ffi: true` and `allow_callbacks: ["blood_ui_live_relayout_cb"]`
- **Android Host**: C (`-std=c23`), Vulkan, `NativeActivity` (no Java/Kotlin code; `android:hasCode="false"`)
- **CI**: GitHub Actions (`.github/workflows/apk.yml`, `.github/workflows/screenshots.yml`) on `ubuntu-24.04` with `permissions: contents: read`, SHA-pinned actions, and SHA-256 verified downloads

## Prerequisites

- [Blood](https://github.com/anomalyco/blood) `0.0.26` and Clang 16 or newer
- For desktop windows or `examples/screenshots` on Linux: Clang 19+, a Vulkan driver, `wgpu-native` v29, and the desktop development packages listed in [`examples/screenshots/README.md`](examples/screenshots/README.md)
- For building the Android APK (`examples/habits-android/build-apk.sh`):
  - `bash` and `zip`
  - JDK (`keytool`)
  - Android SDK with `platforms;android-35` and `build-tools;35.0.0` (`ANDROID_HOME`)
  - Android NDK (`ANDROID_NDK_HOME`)
- Or use [Docker](#docker) to run checks, tests, and APK builds without local installs.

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
    Dep { name: "motion", source: .Blood },
    Dep {
        name: "ui"
        source: .Blood
        allow_ffi: true
        allow_callbacks: ["blood_ui_live_relayout_cb"]
    },
]
```

## Usage

### A Screen

```rust
pub fn draw(s: State, mut v: ui.View<Msg>) {
    let theme: ui.tokens.Theme = .Dark
    bloodyfanguikit.screen(mut v, "screen", theme) { mut v =>
        bloodyfanguikit.app_bar_noted(mut v, "bar", "Habits", "${s.count} taps", theme)
        bloodyfanguikit.content(mut v, "home") { mut v =>
            bloodyfanguikit.liquid_gauge(mut v, "gauge", bloodyfanguikit.fraction(s.count, 10), 160.0, theme)
            bloodyfanguikit.action(mut v, "add", "Add one", theme, .Add)
        }
    }
}
```

`templates/app.blood.in` is a complete app built this way.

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
.github/workflows/           CI: apk.yml (lock, check, test, APK, new-app.sh) and screenshots.yml
*.blood                      Toolkit modules (controls, float, icons, layout, liquid, nav, state, stats, widgets)
*_tests.blood                Toolkit unit tests
package.blood / package.lock Root package manifest and pinned lockfile
workspace.blood              Workspace members and pinned Blood toolchain (0.0.26)
Dockerfile / docker-compose.yml / .dockerignore / .env.example
                             Containerized Blood 0.0.26 + Android API 35 test & APK build environment
new-app.sh                   Generator for new core/desktop/Android apps in examples/
templates/                   Templates used by new-app.sh
examples/
  habits-core/               Shared Habits app logic, screens, persistence, backup validation, and tests
  habits/                    Desktop entry point for Habits
  habits-android/            Android NativeActivity entry point, manifest, icon & data-extraction rules (res/), build-apk.sh, vendored Blood host C files
  screenshots/               Headless Linux PNG renderer for screen and motion verification
  water/                     Standalone desktop water tracker example with saving
```

## Testing & Build

```sh
blood pkg lock
blood check
blood test
blood lint
```

To build the `arm64-v8a` Habits APK:

```sh
export ANDROID_HOME=/path/to/android-sdk
export ANDROID_NDK_HOME=/path/to/android-ndk
./examples/habits-android/build-apk.sh
```

Output: `examples/habits-android/build/habits-debug.apk`.

## Docker

This repository is a Blood UI toolkit and Android/desktop app (there is no web server or HTTP port to expose). The Docker setup containerizes the **Blood `0.0.26` test and Android `arm64-v8a` APK build environment** as a non-root user (`builder`, UID `10001`) with no secrets baked in.

```sh
# Copy optional environment template
cp .env.example .env

# Build the image and run check, test, and APK build
docker compose up --build -d

# Follow build logs
docker compose logs -f

# Stop and remove containers
docker compose down

# Reset build cache and output volumes
docker compose down -v
```

Once the container finishes, the APK and its SHA-256 checksum are stored in the `apk-out` named volume at `/out/habits-debug.apk` and `/out/checksums.txt` (there is no URL to open). Copy them out with:

```sh
docker compose cp builder:/out/habits-debug.apk ./habits-debug.apk
docker compose cp builder:/out/checksums.txt ./checksums.txt
```

To scan the image for vulnerabilities:

```sh
trivy image bloodyfanguikit-builder:0.36.0
# or: docker scout cves bloodyfanguikit-builder:0.36.0
```

## New Days

On Android, the habits app reads the local date when it opens or returns to the screen. On a new date it stores each count and starts again, and records missed days as zero (up to 60). History shows the date of each day stored this way. On desktop you end the day yourself.

## Backup and Restore

On Android, Settings has **Copy backup** and **Restore from clipboard**. Copy the backup, paste it into a note, and before restoring, copy that whole text again. Restoring replaces everything in the app only after validating habit counts, goals, dates, and array lengths (backups are capped at 256 KiB in the Android clipboard bridge and 1 MiB in `state.blood`). The backup is plain text and is not encrypted.

## Screenshots

[`examples/screenshots`](examples/screenshots) renders the screens to PNG files, so layout problems can be seen without a phone. The screenshot tool also writes `frame-*.png`: 75 frames, 25 a second, of the gauge filling.

## Motion

The gauge and its count, the confirm sheet, history bars, buttons and screen changes animate with springs. With the system's reduced-motion preference, springs jump straight to their value. The motion has been checked in headless renders only, not on a phone.

## Signing Android Builds

Android installs a new APK over an old one only if both are signed with the same key. By default, each build generates a throwaway test key (`debug`) with restrictive file permissions (`umask 077`), so updating requires uninstalling first (which deletes app-private data).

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

## Security Notes

- Android cloud backup and device-to-device transfer are disabled (`android:allowBackup="false"`, `android:fullBackupContent="false"`, `res/xml/data_extraction_rules.xml`).
- The Android clipboard bridge (`examples/habits-android/android/host/native_activity.c`) enforces a 256 KiB size cap, uses `O_NOFOLLOW | O_CLOEXEC` and `0600` permissions on transfer files, clears plaintext buffers before freeing, guards against `chdir()` failure, validates JNI references for `NULL`, and skips non-finite accelerometer samples.
- `state.blood` rejects payloads larger than 1 MiB before parsing; `examples/habits-core/backup.blood` validates active and parked habit goals (`> 0`), counts, dates, and vector lengths; `examples/habits-core/dates.blood` and `widgets.blood` guard against `u64` overflow.
- GitHub Actions workflows use least-privilege `permissions: contents: read`, commit-SHA-pinned actions, and SHA-256 verified downloads.

## Downloads / Releases

The GitHub Actions workflow `.github/workflows/apk.yml` runs on push and manual dispatch, verifies the workspace and `new-app.sh` template, and uploads `habits-debug-apk` as a workflow artifact. Tagged releases of the example APK are published on [GitHub Releases](https://github.com/nfsprogramming/bloodyfanguikit-by-BLOOD/releases).

## Limitations

- `save` writes `<path>.tmp` and renames it over `<path>`, but does not `fsync` to disk, so a power cut may lose the latest write.
- Concurrent writers to the same save path share one temporary file (`<path>.tmp`).
- Saves and clipboard backups are unencrypted plaintext (`bfui1` header + version + JSON). Do not store secrets in them.
- By default, `examples/habits-android/build-apk.sh` signs APKs with a throwaway debug keystore generated per build; updating requires uninstalling the previous build first (which clears app-private saved data). See [Signing Android Builds](#signing-android-builds) to keep one key across updates.
- The toolkit targets Blood `0.0.26`. Local checks on older Blood toolchains (e.g. `0.0.23`) fail lockfile version checks.
- No notifications, runtime permissions prompts, or encryption at rest are included.
- `examples/habits-android/build-apk.sh` and `new-app.sh` are Bash scripts requiring `bash` (and `zip` for APK packaging).

## Contributing

Issues and pull requests are welcome. Run `blood check` and `blood test` with Blood `0.0.26` before submitting changes.

## License

- Toolkit and examples: [MIT License](LICENSE) — Copyright (c) 2026 nfsprogramming.
- Vendored Android host files in `examples/habits-android/android/`: [MIT License](examples/habits-android/android/BLOOD-LICENSE) — Copyright (c) 2026 Anomaly.
