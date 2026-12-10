# Configuration Classes

This document lists all configuration classes marked with `@Config()`.

## Theme


| name                 | description                                                                    | type                | default                                                                |
| -------------------- | ------------------------------------------------------------------------------ | ------------------- | ---------------------------------------------------------------------- |
| mode                 | Color mode: `system`, `light`, or `dark`.                                      | ThemeMode           | ThemeMode.system                                                       |
| fontFamily           | Custom font family. Uses the system default when unset.                        | String?             | null                                                                   |
| fontSize             | Base font size in logical pixels. Other UI sizes scale from this value.        | double              | 14.00                                                                  |
| iconSize             | Icon size in logical pixels. Defaults to `fontSize` when unset.                | double?             | null                                                                   |
| iconPriority         | Order in which icon sources are tried when rendering an icon.                  | List\<IconType\>    | [IconType.flutter, IconType.direct, IconType.linux, IconType.nerdFont] |
| iconFlutterVariation | Flutter icon variation: `normal`, `rounded`, or `sharp`.                       | ConfigIconVariation | ConfigIconVariation.normal                                             |
| iconFlutterTwoTone   | Use two-tone Flutter icons. Currently not implemented.                         | bool                | false                                                                  |
| iconFlutterFill      | Flutter icon fill value between 0 and 1.                                       | double              | 0.00                                                                   |
| iconFlutterWeight    | Flutter icon weight between 100 and 700.                                       | double              | 400.00                                                                 |
| primaryColor         | Primary seed color used to derive the Material color scheme.                   | MyColor             | MyColor(0xFF2196F3)                                                    |
| secondaryColor       | Secondary color. Derived from `primaryColor` when unset.                       | MyColor?            | null                                                                   |
| tertiaryColor        | Tertiary color. Derived from `primaryColor` when unset.                        | MyColor?            | null                                                                   |
| errorColor           | Error color. Derived from `primaryColor` when unset.                           | MyColor?            | null                                                                   |
| backgroundColor      | Window background color. Accepts one color or a `[light, dark]` pair.          | AdaptativeColor?    | null                                                                   |
| foregroundColor      | Foreground color used for text and icons.                                      | MyColor?            | null                                                                   |
| backgroundOpacity    | Background opacity between 0 and 1.                                            | double              | 1.00                                                                   |
| shadows              | Shadow strength multiplier for elevated surfaces.                              | double              | 1.00                                                                   |
| buttonRounding       | Corner radius for buttons.                                                     | double              | 12.00                                                                  |
| containerRounding    | Corner radius for containers, popovers, and other surfaces.                    | double              | 24.00                                                                  |
| activeBorderSize     | Border width for active surfaces.                                              | double              | 2.00                                                                   |
| inactiveBorderSize   | Border width for inactive surfaces. Defaults to `activeBorderSize` when unset. | double?             | null                                                                   |
| activeBorderColors   | Gradient colors for active borders.                                            | List\<MyColor\>     | [MyColor(0xee33ccff), MyColor(0xee00ff99)]                             |
| inactiveBorderColors | Gradient colors for inactive borders.                                          | List\<MyColor\>     | [MyColor(0xaa595959)]                                                  |
| activeBorderAngle    | Gradient angle in degrees for active borders.                                  | double              | 45.00                                                                  |
| inactiveBorderAngle  | Gradient angle in degrees for inactive borders.                                | double              | 45.00                                                                  |

## Main


|name|description|type|default|
|--|--|--|--|
|defaultMonitor| Index of the output used for root-level `Wings` and `Layer` blocks.&#10;&#10; `Monitor { id = ... }` blocks target an output explicitly. Root blocks use&#10; this value.|int|0|
|socketPath| Path to the Unix socket used by the Waywing control server.&#10;&#10; Defaults to `$XDG_RUNTIME_DIR/waywing/waywing.sock`.|String?|null|
|focusGrab| Whether to add a full-screen input barrier while a popover is open.|bool|false|
|focusContainerOnMouseOver| Whether containers focus themselves when the pointer enters and unfocus when it leaves.|bool|true|
|enableAnimations| Master switch for motion and animations.|bool|true|
|animationSpeed| Animation speed multiplier. Higher values make animations faster.|double|1.00|
|animationDamping| Animation damping multiplier. Higher values reduce oscillation.|double|1.00|
|animationFitting| How content that does not fit is animated: `clip` or `stretch`.|AnimationFitting|AnimationFitting.clip|
|animationSwitching| How switching between views is animated: `fadeThrough` or `slide`.|AnimationSwitching|AnimationSwitching.fadeThrough|
|defaultRequestKeyboardFocus| Default for [LayerConfig.requestKeyboardFocus].&#10;&#10; Individual `Layer` blocks can override this.|bool|false|
|internalDebugIcons| Show debug tooltips describing how icons were resolved.|bool|false|
|logging| Logging configuration.|[Logging](#Logging)||
|theme| Theme configuration.|[Theme](#Theme)||
|dynamicSchemas||List\<(String, Object)\>||

## Layer


|name|description|type|default|
|--|--|--|--|
|layer| Layer where this surface is rendered: `background`, `bottom`, `top` or `overlay`.|FiloLayer|FiloLayer.top|
|requestKeyboardFocus| Whether this layer may request keyboard focus.&#10;&#10; Defaults to `defaultRequestKeyboardFocus`.|bool?|null|
|dynamicSchemas||List\<(String, Object)\>||

## Monitor


|name|description|type|default|
|--|--|--|--|
|id| Output index for this monitor. Defaults to `defaultMonitor`.|int?|null|
|dynamicSchemas||List\<(String, Object)\>||

## Wings & Defaults


|name|description|type|default|
|--|--|--|--|
|dynamicSchemas||List\<(String, Object)\>||

## Logging


|name|description|type|default|
|--|--|--|--|
|levelFilter| Minimum level for log messages not covered by `typeLevelFilters`.|Level|(kDebugMode ? Level.trace : Level.info)|
|typeLevelFilters| Per-logger level overrides, keyed by logger type name.|Map\<String, Level\>|{ }|
|outputPath| File path to write logs to. When unset, logs are not written to a file.|String?|null|

## Notifications


|name|description|type|default|
|--|--|--|--|
|alignment| Screen alignment where notifications are placed.|Alignment|Alignment.topLeft|
|marginLeft| Margin between notifications and the left screen edge.|double|32.00|
|marginRight| Margin between notifications and the right screen edge.|double|32.00|
|marginTop| Margin between notifications and the top screen edge.|double|32.00|
|marginBottom| Margin between notifications and the bottom screen edge.|double|32.00|
|autoExpand| Whether notifications start expanded instead of showing only the summary.|bool|false|
|showProgressBar| Show a progress bar for notifications that have a timeout.|bool|false|

## NotificationsService


|name|description|type|default|
|--|--|--|--|
|defaultSoundFile| Sound file played for notifications that do not specify their own sound.|String?|null|
|soundCooldown| Minimum time between repeated sounds for the same application.|Duration|Duration(minutes: 1)|
|soundVolume| Notification sound volume between 0 and 100.|int|100|

## CapsLock


|name|description|type|default|
|--|--|--|--|
|reserveSpace| Keep the indicator's space reserved even when the lock is inactive.|bool|false|

## NumLock


|name|description|type|default|
|--|--|--|--|
|reserveSpace| Keep the indicator's space reserved even when the lock is inactive.|bool|false|

## Drawer


|name|description|type|default|
|--|--|--|--|
|side| Screen edge from which the drawer appears.|ScreenEdge|ScreenEdge.bottom|
|dynamicSchemas||List\<(String, Object)\>||

## Container


|name|description|type|default|
|--|--|--|--|
|side| Screen edge the container is attached to.|ScreenEdge|ScreenEdge.top|
|align| Position along [side]: `start`, `center`, `end`, or a number in `[-1, 1]`.&#10;&#10; For `top` and `bottom`, `start` is left and `end` is right. For `left` and&#10; `right`, `start` is top and `end` is bottom.|double|0.00|
|marginLeft| Margin between the container and the left screen edge.|double|0.00|
|marginRight| Margin between the container and the right screen edge.|double|0.00|
|marginTop| Margin between the container and the top screen edge.|double|0.00|
|marginBottom| Margin between the container and the bottom screen edge.|double|0.00|
|width| Container width. When unset, the feather decides its own width.|double?|null|
|height| Container height. When unset, the feather decides its own height.|double?|null|
|showContainer| Whether to draw the container surface (background, border and shadow) around the feather. When false, only the feather is drawn.|bool|true|
|takesInput| Whether the container receives pointer input. When false, clicks and scrolls pass through to whatever is behind it.|bool|true|
|opacity| Opacity of the container and its content, from 0 to 1. A fully transparent container does not take input.|double|1.00|
|exclusiveSizeLeft| Space reserved on the left edge. Defaults to the container size when attached to the left.|double?|null|
|exclusiveSizeRight| Space reserved on the right edge. Defaults to the container size when attached to the right.|double?|null|
|exclusiveSizeTop| Space reserved on the top edge. Defaults to the container size when attached to the top.|double?|null|
|exclusiveSizeBottom| Space reserved on the bottom edge. Defaults to the container size when attached to the bottom.|double?|null|
|dynamicSchemas||List\<(String, Object)\>||

## Modal


|name|description|type|default|
|--|--|--|--|
|barrierColor| Color of the backdrop behind the modal.|MyColor|MyColor(0x8A000000)|
|barrierDismissible| Whether clicking the backdrop closes the modal. Currently not implemented.|bool|true|
|maxWidth| Maximum modal width.|double?|null|
|maxHeight| Maximum modal height.|double?|null|
|dynamicSchemas||List\<(String, Object)\>||

## Battery


|name|description|type|default|
|--|--|--|--|
|enablePulse| Play a pulse animation in the battery to call the user's attention.|bool|true|
|enableProfile| Enable power profile functionality.&#10;&#10; This option only matters if power-profiles-daemon is installed. Otherwise&#10; the profile service is disabled regardless.|bool|true|
|automaticProfileSwitching| Automatically switch power profiles based on the battery level. Currently not implemented.|bool|true|
|saverProfile| Power profile to use below `profileThreshold`. Currently not implemented.|String|"power-saver"|
|normalProfile| Power profile to use above `profileThreshold`. Currently not implemented.|String|"balanced"|
|profileThreshold| Battery percentage below which the saver profile is selected. Currently not implemented.|double|30.00|
|lightningColor| Color of the lightning icon that indicates the battery is charging.|MyColor|MyColor(0xFFFFC107)|

## BatteryService


|name|description|type|default|
|--|--|--|--|
|useMock| Use a mock implementation for development only.|bool|false|

## SystemTray


|name|description|type|default|
|--|--|--|--|
|iconSize| Tray icon size. Defaults to `theme.iconSize`.|double?|null|

## Clock


|name|description|type|default|
|--|--|--|--|
|use24HourFormat| Use 24-hour time (for example `13:30`) instead of 12-hour time with AM/PM.|bool|false|

## NetworkManager


|name|description|type|default|
|--|--|--|--|
|showConnectionNameIndicator| Show the active connection name next to the network icon.|bool|false|
|showUploadIndicator| Show upload throughput.|bool|false|
|showDownloadIndicator| Show download throughput.|bool|false|
|showThroughputIndicator| Show a combined throughput indicator.|bool|true|
|excludedDeviceTypes| NetworkManager device types to exclude, for example `"loopback"`.|List\<String\>|[ ]|

## NetworkManagerService


|name|description|type|default|
|--|--|--|--|
|excludedDeviceTypes| NetworkManager device types that are hidden from all network indicators.|List\<String\>|[ ]|

## BitwardenService


|name|description|type|default|
|--|--|--|--|
|bwPath| Path to the Bitwarden CLI executable.|String|"bw"|

## VolumeService


|name|description|type|default|
|--|--|--|--|
|maxVolume| Maximum volume percentage.|int|100|
|volumeStep| Step size in percent for volume changes.|int|5|
|groupByApplication| Group application volume controls by application instead of by stream.|bool|true|

## Volume


|name|description|type|default|
|--|--|--|--|
|maxVolume| Maximum volume percentage for this Volume feather. Defaults to `VolumeService.maxVolume`.|int?|null|
|volumeStep| Step size in percent for this Volume feather. Defaults to `VolumeService.volumeStep`.|int?|null|
|showPercentageIndicator| Show the volume percentage next to the volume icon.|bool|true|
|showSeparateMicIndicator| Show a separate indicator for microphone/input volume.|bool|false|
|tooltipOnVolumeChangeDuration| How long the volume tooltip stays visible after a volume change.&#10;&#10; Set to zero to disable the tooltip.|Duration|Duration(milliseconds: 1500)|

## Bar


|name|description|type|default|
|--|--|--|--|
|side| Screen edge where the bar is anchored.|ScreenEdge|ScreenEdge.bottom|
|size| Bar thickness in logical pixels.|int|30|
|marginLeft| Margin between the bar and the left screen edge.|double|0.00|
|marginRight| Margin between the bar and the right screen edge.|double|0.00|
|marginTop| Margin between the bar and the top screen edge.|double|0.00|
|marginBottom| Margin between the bar and the bottom screen edge.|double|0.00|
|exclusiveSizeLeft| Space reserved on the left edge. Defaults to the bar size when the bar is on the left.|double?|null|
|exclusiveSizeRight| Space reserved on the right edge. Defaults to the bar size when the bar is on the right.|double?|null|
|exclusiveSizeTop| Space reserved on the top edge. Defaults to the bar size when the bar is on the top.|double?|null|
|exclusiveSizeBottom| Space reserved on the bottom edge. Defaults to the bar size when the bar is on the bottom.|double?|null|
|containerType| How the bar draws its background: `full`, `section`, `button`, or `none`.|BarContainerType|BarContainerType.full|
|rounding| Corner radius for the bar container. Defaults to `theme.containerRounding`.|double?|null|
|shadows| Shadow strength multiplier for the bar. Defaults to `1`.|double?|null|
|indicatorMinSize| Minimum size of bar indicators. Defaults to the bar size.|double?|null|
|indicatorPadding| Padding between indicators and the bar edge. Defaults to `size / 8`.|double?|null|
|dynamicSchemas||List\<(String, Object)\>||

## Bar Start / Center / End


|name|description|type|default|
|--|--|--|--|
|dynamicSchemas||List\<(String, Object)\>||

## Spacer


|name|description|type|default|
|--|--|--|--|
|size| Spacer length in logical pixels.|double|12.00|

## Divider


|name|description|type|default|
|--|--|--|--|
|size| Divider length in logical pixels.|double|12.00|
|thickness| Divider line thickness.|double|2.00|
|indent| Space between the divider and both ends of the bar.|double|6.00|

## Image


|name|description|type|default|
|--|--|--|--|
|path| Path to the image file. Use an absolute path.|String||
|fit| How the image fits the available space: `fill`, `contain`, `cover`, `fitWidth`, `fitHeight`, `none`, or `scaleDown`.|BoxFit|BoxFit.cover|
|alignment| How the image is aligned inside the available space.|Alignment|Alignment.center|
|opacity| Opacity of the image, from `0` (invisible) to `1` (fully opaque).|double|1.00|
|dim| Strength of a black overlay painted over the image, from `0` to `1`.|double|0.00|
|blur| Gaussian blur sigma in logical pixels. `0` disables the blur.|double|0.00|
|unfocusedOpacity| Opacity when the image is not focused. Defaults to `opacity`.|double?|null|
|unfocusedDim| Dim when the image is not focused. Defaults to `dim`.|double?|null|
|unfocusedBlur| Blur when the image is not focused. Defaults to `blur`.|double?|null|

## Frame


|name|description|type|default|
|--|--|--|--|
|size| Frame thickness in logical pixels on all sides.|double|12.00|
|sizeLeft| Left frame thickness. Defaults to `size`.|double?|null|
|sizeRight| Right frame thickness. Defaults to `size`.|double?|null|
|sizeTop| Top frame thickness. Defaults to `size`.|double?|null|
|sizeBottom| Bottom frame thickness. Defaults to `size`.|double?|null|
|rounding| Frame corner radius. Defaults to `theme.containerRounding`.|double?|null|

## SessionService


|name|description|type|default|
|--|--|--|--|
|lockCommand| Command and arguments used to lock the screen. When unset, the systemd&#10; integration is used.|List\<String\>?|null|
|sleepCommand| Command and arguments used to put the device to sleep. When unset, the&#10; systemd integration is used.|List\<String\>?|null|
|rebootCommand| Command and arguments used to reboot the device. When unset, the systemd&#10; integration is used.|List\<String\>?|null|
|poweroffCommand| Command and arguments used to shut the device down. When unset, the&#10; systemd integration is used.|List\<String\>?|null|

## AppLauncher


|name|description|type|default|
|--|--|--|--|
|terminalCommand| Terminal executable used for applications that request to run in a terminal.|String?|null|
|iconSize| Application icon size. Defaults to the current XDG icon theme size.|int?|null|

## Aria2Service


|name|description|type|default|
|--|--|--|--|
|rpcUri| aria2 JSON-RPC endpoint, for example `ws://localhost:6800/jsonrpc`.|String||
|rpcSecret| aria2 RPC secret. Leave unset when the endpoint has no secret.|String?|null|

## Aria2


| name                      | description                                                                             | type | default |
| ------------------------- | --------------------------------------------------------------------------------------- | ---- | ------- |
| showDownloadSpeed         | Show the current download speed.                                                        | bool | true    |
| showUploadSpeed           | Show the current upload speed.                                                          | bool | true    |
| showActiveCount           | Show the number of active downloads.                                                    | bool | false   |
| showWaitingCount          | Show the number of waiting downloads.                                                   | bool | false   |
| showStoppedCount          | Show the number of stopped downloads.                                                   | bool | false   |
| showOnlyNonZeroIndicators | Hide counters and speed indicators when their value is zero. Currently not implemented. | bool | false   |

