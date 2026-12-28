# Changelog

## [0.0.25] - Unreleased

## [0.0.24] - 2026-12-27

### Added

- Lens magnifier wing that opens a zoomed lens around the pointer, with
  `toggle`, `zoomIn`, and `zoomOut` actions.

## [0.0.23] - 2026-12-25

### Fixed

- System tray items from different apps that report the same StatusNotifierItem
  `Id` no longer collide and break the bar. Each item gets a unique per-app
  identifier at registration.

## [0.0.22] - 2026-12-13

### Changed

- Control server action paths now spell out the monitor and layer, e.g.
  `monitor@DP-3.layer@overlay.AppLauncher/toggle` instead of
  `monitor.DP-3.layeroverlay.AppLauncher/toggle`. Update keybinds and scripts
  that use the old full paths.
- Action paths can be shortened to a unique suffix, so
  `waywingctl AppLauncher/toggle` works when only one registered action ends
  that way. Ambiguous suffixes return `400` with the matching paths.

### Fixed

- Unknown control server actions now return a body with matching action paths
  and a hint to run `waywingctl list`, instead of a bare `404`.

## [0.0.21] - 2026-12-13

### Multi-monitor and layered windows

WayWing can now run a separate shell surface for every monitor, and stack
surfaces on the different wlr-layer-shell layers.

```text
defaultMonitor = "DP-1"

Wings {
  # Still the simple case: everything here goes to DP-1, top layer.
}

Monitor {
  id = "HDMI-A-1"
  Wings { Bar { ... } }

  Layer {
    layer = "overlay"
    Wings { Notifications }
  }
}
```

- `Monitor` groups wings for one output. Its `id` is the output name as given
  by the compositor, and defaults to `defaultMonitor`.
- `Layer` chooses the layer: `background`, `bottom`, `top` (the default) or
  `overlay`. It can be nested in `Monitor` or used at the root.
- Root `Wings` still work unchanged and are treated as
  `Monitor(defaultMonitor) -> Layer(top) -> Wings`.
- Duplicate monitors or duplicate layers on the same monitor are merged, with
  a warning in the logs.
- `Layer.requestKeyboardFocus` can override
  `defaultRequestKeyboardFocus` for that one surface.

### Image

Set an image as the desktop background by placing it on the `background` layer:

```text
Layer {
  layer = "background"
  Wings {
    Image {
      path = "/home/me/Pictures/wallpaper.png"
    }
  }
}
```

`Image` can also be nested inside other feathers, such as a Bar, Drawer or
Modal. `path` must be an absolute path to an image file, `fit` controls how the
image fills the available space (`cover` by default), and `alignment` positions
it inside that space.

- `opacity` fades the image (default `1`), `dim` darkens only the image pixels
  (default `0`, transparent areas stay transparent) and `blur` applies a
  GPU-backed Gaussian blur (default `0`, disabled).
- `unfocusedOpacity`, `unfocusedDim` and `unfocusedBlur` override those values
  while the image is not focused. A background `Image` wing is focused when its
  monitor is the compositor's focused output; a nested image follows the focus
  of the container that hosts it, falling back to its monitor, and is unfocused
  when neither can be resolved.
- Focus and config changes are animated with the theme's effect motion.
- Blur is opt-in because re-blurring a large image is expensive; `dim` is the
  cheap way to de-emphasize an unfocused wallpaper.

### Container

`Container` attaches a single feather to a screen edge, with no strip
stretching across the whole screen:

```text
Wings {
  Container {
    side = "right"
    align = "start"
    marginRight = 16
    marginTop = 16
    width = 320
    Clock
  }
}
```

`side` chooses the edge, `align` places it along that edge (`start`, `center`,
`end`, or a number in `-1..1`), and `width`/`height` size it; when unset, the
feather decides its own size. A container attached to an edge reserves space on
that edge automatically, which `exclusiveSizeLeft`, `exclusiveSizeRight`,
`exclusiveSizeTop` and `exclusiveSizeBottom` can override. The feather is shown
as a popover, so only feathers with a popover (Clock, Volume, NetworkManager,
AppLauncher, ...) make sense inside it.

`showContainer = false` drops the background, border and shadow and draws only
the feather. `takesInput = false` makes the container click-through, so clicks
and scrolls reach whatever is behind it. `opacity` fades the whole thing; a
fully transparent container never takes input.

### Breaking Changes

- `animationEnable` → `enableAnimations`
- `monitor` → `defaultMonitor`
- `requestKeyboardFocus` → `defaultRequestKeyboardFocus`
- `socket` → `socketPath`
- `Clock.militar` → `Clock.use24HourFormat`
- `Modal.barrierDismissable` → `Modal.barrierDismissible`
- `AppLauncher.terminal` → `AppLauncher.terminalCommand`
- `Logging.output` → `Logging.outputPath`
- `NotificationsService.soundDefaultFilename` → `NotificationsService.defaultSoundFile`
- `VolumeService.groupByApp` → `VolumeService.groupByApplication`
- `NetworkManager.deviceTypeFilter` → `NetworkManager.excludedDeviceTypes`
- `NetworkManagerService.deviceTypeFilter` → `NetworkManagerService.excludedDeviceTypes`
- `Aria2.showIndicatorsOnlyWhenNotZero` → `Aria2.showOnlyNonZeroIndicators`
- `Battery.automaticProfileChanging` → `Battery.automaticProfileSwitching`
- `Battery.batteryThreshold` → `Battery.profileThreshold`
