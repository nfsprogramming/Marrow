# Screenshots

Renders the habits screens to PNG files without opening a window.

It needs what Blood's `ui` needs on Linux: Clang 19 or newer, a Vulkan driver (`mesa-vulkan-drivers` renders without a graphics card), `wgpu-native` v29 in `/usr/local`, and the Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig development packages.

```sh
blood pkg lock
CC=clang-19 blood build screenshots.main -o /tmp/shot
mkdir -p shots && cd shots && /tmp/shot
```

The Screenshots workflow does the same on every push and uploads the pictures. They are Linux renders: fonts and system bars differ on a phone.
