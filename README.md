# WayWing

WayWing is a configurable Wayland desktop shell: a status bar plus popovers, notifications, an app launcher, a system tray and other widgets, all composed and themed from a single declarative config.

See [CONFIGURATION.md](CONFIGURATION.md) for all configuration options.

## Why WayWing?

WayWing sits between [Waybar](https://github.com/Alexays/Waybar) and [Quickshell](https://quickshell.org/).

Waybar is easy to set up but limits what you can build. Quickshell can build almost anything, but it asks for a lot of effort and knowledge. WayWing aims for the sweet spot between them: roughly **95% of the control and customization for 5% of the effort**. It exposes a small set of options that still cover a wide range of layouts and looks, so you can make it yours without writing a whole shell from scratch.

## Tech stack

WayWing is written in [Dart](https://dart.dev) and built with [Flutter](https://flutter.dev) for the UI.

- **Windowing**: [filo](https://github.com/ross96D/filo), a custom Flutter embedding/windowing backend with a small [Zig](https://ziglang.org) host, runs the app directly as a Wayland layer-shell client instead of through the GTK runner.
- **Compositor integration**: [niri](https://github.com/YaLTeR/niri) and [Hyprland](https://hypr.land) over their IPC protocols.
- **Desktop services**: [D-Bus](https://www.freedesktop.org/wiki/Software/dbus/) for notifications and the [StatusNotifier](https://www.freedesktop.org/wiki/Specifications/StatusNotifierItem/) system tray, plus [NetworkManager](https://networkmanager.dev), [UPower](https://upower.freedesktop.org), [PulseAudio](https://www.freedesktop.org/wiki/Software/PulseAudio/) and [aria2](https://aria2.github.io).
- **Configuration**: [config.dart](https://github.com/ross96D/config.dart), a declarative config format that is reloaded live when the file changes.
- **Build**: a [Nix](https://nixos.org) flake provides reproducible builds and a dev shell with the pinned Flutter and Zig toolchain.

## Status

WayWing is pre-1.0. Configuration and APIs may change between releases; see [CHANGELOG.md](CHANGELOG.md).

## A note on AI

WayWing started as a fully hand-written project. Development almost stopped because there was not enough time to keep it going, but it is alive again thanks to AI agents, which now help write and review code.

## Developing

### Using custom "Winged" flutter widgets

To properly support our theming and functionality, make sure to use our following custom widgets instead of the default flutter counterparts. Using the default flutter widgets will cause them to look off, not react to style config, or not function properly.

#### Use WingedButton instead of default flutter Button, InkWell, ListTile, etc.

WingedButton works similarly to builtin flutter material button widgets, but follows the user config and waywing style.

#### Use WingedIcon instead of Icon widget

WingedIcon is a custom widget that accepts any combination of a flutter icon, the name for an xdg icon, or a textIcon character from something like a NerdFont. At runtime, the appropriate alternative will be rendered according to user config, and fallbacks will be used in the order defined in user config.

- **Use SymbolsVaried instead of default flutter Icons**
For the actual IconData you pass to WingedIcon.flutterIcon, prefer using a constant from SymbolsVaried, which has all [official material symbol icons](https://fonts.google.com/icons). You can use other IconData, but it won't support customization like fill, weight, variant, etc.

#### Use Motions instead of default flutter animations.

We use [Material Motions](https://pub.dev/packages/motor). (TODO: 1 write about why we use this, benefits vs. normal animations)

- **Use implicit motion widgets (MotionContainer, MotionPadding, etc.) instead of default flutter implicitly animated widgets (AnimatedContainer, AnimatedPadding, etc.).**
The implicit motion widgets work exactly like flutter implicitly animated widgets. The only difference is they receive a Motion instead of duration and curve.

- **Use MotionController instead of AnimationController.**
MotionController works very similarly to AnimationController, but there are some differences, see relevant [motor package docs](https://pub.dev/packages/motor#low-level-motion-control).

The Motions used on widgets and controllers should be obtained be from config, for example: `mainConfig.motions.standard.spatial.normal`. To understand how to decide which motion to use, see [material design spec](https://m3.material.io/styles/motion/overview/how-it-works#91dfe12e-1e79-4417-a27e-33049358b149).

#### Use WingedContainer instead of Card or Material

This is only relevant when creating new surfaces, like when implementing a new Wing; if you are only creating a Feather then the Wing where it will be added should take care of this. WingedContainer is a widget that should be the root of any surface you create. It provides a background, shadows, and flutter Material base all according to waywing config. Also, WingedContainer creates an InputRegion (TODO: 1 add link to explain InputRegion) by default, so if you try to create a new surface without it, mouse input won't work.

- **Use ExternalRoundedCornersBorder instead of RoundedRectangleBorder.** It can do everything RoundedRectangleBorder can do
and also supports the "external" curving out corners, by setting negative radius. It also has support for active/inactive 
borders when used in a WingedContainer. The shape of a WingedContainer should always be ExternalRoundedCornersBorder, unless
you want to implement a really weird custom shape.

#### Use WingedPopover instead of Dialogs, Pages, Tooltips, etc.

TODO: 1 write WingedPopover docs, kinda complicated. Also about WingedModal and WingedContextMenu

### Nix

The default package builds the filo Wayland host:

```sh
nix build .#default
```

Run `nix run .#default` outside `nix develop`: the dev shell's `FILO_ENGINE_LIB`
(debug/JIT engine) overrides the release bundle's engine and breaks AOT startup.

`nix build .#gtk` builds the same source with the GTK runner. It is
compile-only: the Dart entrypoint installs the filo windowing backend, so the
GTK bundle will not run.

`nix develop` provides Flutter 3.47.7, Zig 0.17.1, the filo engine/ICU data and
the precompiled nucleo library. To use the flake from a NixOS configuration:

```nix
inputs.waywing.url = "github:Wishmater/waywing/windowing";
# ...
environment.systemPackages = [ inputs.waywing.packages.${pkgs.system}.default ];
```

