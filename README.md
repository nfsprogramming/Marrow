# bloodyfanguikit

A mobile-style UI toolkit for [Blood](https://github.com/anomalyco/blood) apps, with state saving.

## Toolkit

| Function | What it draws or does |
|---|---|
| `screen`, `content` | Themed full screen and its scrolling middle |
| `app_bar`, `back_bar` | Title bar, with or without Back |
| `bottom_nav` | Bottom tabs |
| `Nav` | Tabs plus a stack of screens (`select`, `push`, `back`, `current`) |
| `section`, `stat`, `goal_bar` | Card, large number, progress toward a goal |
| `action`, `list_row`, `stepper` | Main button, list row, minus and plus control |
| `button` | 48-point button in `Primary`, `Secondary` or `Ghost` |
| `segmented` | One choice out of a few, as buttons in a row |
| `confirm_panel` | Asks before an action, with the buttons near the thumb |
| `bar_chart` | Bars for the newest 7 values against a goal |
| `days_met`, `streak`, `best` | History numbers |
| `safe_area` | Keeps content clear of the phone's status and gesture bars |

For switches, dialogs, sliders, toasts and more, use `ui.kit` directly.

[`examples/habits`](examples/habits) is a small app using all of it.

# Saving state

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

The `match` is a sketch: the four functions in it are yours.

## Start a new app

```sh
./new-app.sh notes com.yourname.notes
blood pkg lock && blood test
```

This creates `examples/notes-core` (screens and saving), `examples/notes` (desktop) and `examples/notes-android`. The package id is optional.

## Capabilities

`caps: [.Fs]`: file access, for `save` and `load`. It depends on Blood's `ui`, which contains native code (FFI).

## Prerequisites

- Blood 0.0.26 and Clang 16 or newer
- To open a window on Linux: Clang 19 or newer, a Vulkan driver, `wgpu-native` v29 and the desktop development packages listed in Blood's README

## Install

Add these to your app's `package.blood`, then run `blood pkg lock`:

```blood
deps: [
    Dep { name: "bloodyfanguikit", source: .Git { url: "https://github.com/nfsprogramming/bloodyfanguikit-by-BLOOD", branch: "main" }, caps: [.Fs] },
    Dep { name: "ui.tokens", source: .Blood },
    Dep {
        name: "ui"
        source: .Blood
        allow_ffi: true
        allow_callbacks: ["blood_ui_live_relayout_cb"]
    },
]
```

## API

| Function | What it does |
|---|---|
| `save(path, value, version)` | Writes a temporary file, then renames it over the old save |
| `load<T>(path, version)` | Reads a save |
| `pack(value, version)` / `unpack<T>(text, version)` | Same format, no file access |
| `snapshot(value, version, mut out)` / `restore<T>(bytes, version)` | For Android's `blood_android_snapshot` and `blood_android_open` |

`T` needs `@derive(std.Json)`. Bump `version` when you change `T`.

## Limits

- On Android, the habits app saves to its private folder. Uninstalling the app deletes it, and each CI build is signed with a new test key, so installing a new build means uninstalling first.
- `save` does not force data to disk, so a power cut may lose the latest save.
- One writer at a time: concurrent saves share one temporary file.
- Not encrypted. Don't store secrets.
- Tested with Blood 0.0.26 on Linux, using headless layout tests. The Android app has been viewed on one phone; no desktop window has been viewed.
- Buttons come from `ui.kit` and are 40 pt tall, under Android's 48 dp guideline.
- No notifications or permissions yet.

## Example

[`examples/water`](examples/water) is a water tracker that remembers your total. It saves to the folder you run it from.

## Build and test

```sh
blood pkg lock
blood check
blood test
blood lint
blood run habits.main
```

## Project structure

```text
*.blood                   the toolkit
examples/habits-core/     app screens, shared by both targets
examples/habits/          desktop app
examples/habits-android/  Android app and build-apk.sh
examples/water/           water tracker with saving
```

## Android

`examples/habits-android/build-apk.sh` builds a debug-signed arm64 APK. It needs the Android SDK (platform 35, build-tools 35.0.0), the NDK, a JDK and `zip`. The `apk` GitHub Actions workflow runs it and attaches the APK to the run.

The Android host files are copied from Blood (MIT, see `examples/habits-android/android/BLOOD-LICENSE`). `native_activity.c` is changed to report the system bar heights and to run in the app's private folder, so `save` and `load` work with relative paths.

## Contributing

Issues and pull requests are welcome. Run `blood check` and `blood test` first.

## License

MIT
