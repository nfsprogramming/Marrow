# Marrow

A mobile-style UI toolkit for [Blood](https://github.com/anomalyco/blood) apps, with state saving.

| Package | What you get |
|---|---|
| `marrow` | Save and load your app's state |
| `marrow.ui` | Screen layout, bars, navigation and widgets, built on Blood's `ui` and `ui.kit` |

## Toolkit

| Function | What it draws or does |
|---|---|
| `screen`, `content` | Themed full screen and its scrolling middle |
| `app_bar`, `back_bar` | Title bar, with or without Back |
| `bottom_nav` | Bottom tabs |
| `Nav` | Tabs plus a stack of screens (`select`, `push`, `back`, `current`) |
| `section`, `stat`, `goal_bar` | Card, large number, progress toward a goal |
| `action`, `list_row`, `stepper` | Main button, list row, minus and plus control |

For switches, dialogs, sliders, toasts and more, use `ui.kit` directly.

[`examples/habits`](examples/habits) is a small app using all of it.

# Saving state

```rust
@derive(std.Json) struct State { ml: u64 }

marrow.save("state.marrow", state, 1)?

match marrow.load<State>("state.marrow", 1)? {
    .Missing => start_fresh()
    .Ok(state) => resume(state)
    .OtherVersion(old) => migrate(old.version, old.json)
    .Corrupt => report()
}
```

The `match` is a sketch: the four functions in it are yours.

## Capabilities

| Package | Declared in `package.blood` | What that means |
|---|---|---|
| `marrow` | `caps: [.Fs]` | File access, for `save` and `load` |
| `marrow.ui` | `caps: []` | No host access. It depends on Blood's `ui`, which contains native code (FFI) |

## Prerequisites

- Blood 0.0.26 and Clang 16 or newer
- To open a window on Linux: Clang 19 or newer, a Vulkan driver, `wgpu-native` v29 and the desktop development packages listed in Blood's README

## Install

Add these to your app's `package.blood`, then run `blood pkg lock`:

```blood
deps: [
    Dep { name: "marrow", source: .Git { url: "https://github.com/nfsprogramming/marrow", branch: "main", path: "marrow" }, caps: [.Fs] },
    Dep { name: "marrow.ui", source: .Git { url: "https://github.com/nfsprogramming/marrow", branch: "main", path: "ui" } },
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

- On Android, `snapshot` covers Activity recreation only. State is lost when the app is closed for good.
- `save` does not force data to disk, so a power cut may lose the latest save.
- One writer at a time: concurrent saves share one temporary file.
- Not encrypted. Don't store secrets.
- Tested with Blood 0.0.26 on Linux, using headless layout tests. Not yet viewed in a real window or on a phone.
- Buttons come from `ui.kit` and are 40 pt tall, under Android's 48 dp guideline.
- No Android build script, notifications or permissions yet.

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
marrow/           state saving
ui/               toolkit
examples/habits/  app using the toolkit
examples/water/   water tracker with saving
```

## Contributing

Issues and pull requests are welcome. Run `blood check` and `blood test` first.

## License

MIT
