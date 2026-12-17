import "package:dbus/dbus.dart";
import "package:flutter/material.dart";
import "package:fz_icons/fz_icons.dart";
import "package:path/path.dart";
import "package:waywing/modules/system_tray/service/status_item.dart";
import "package:waywing/modules/system_tray/service/system_tray_service.dart";
import "package:waywing/modules/system_tray/system_tray_feather.dart";
import "package:waywing/widgets/winged_widgets/winged_button.dart";
import "package:waywing/widgets/pixmap_icon_image_data.dart";
import "package:waywing/widgets/winged_widgets/winged_popover.dart";

class SystemTrayIndicator extends StatelessWidget {
  final SystemTrayService service;
  final SystemTrayConfig configuration;
  final OrgKdeStatusNotifierItemValues item;
  final WingedPopoverController popover;

  const SystemTrayIndicator({
    super.key,
    required this.service,
    required this.configuration,
    required this.item,
    required this.popover,
  });

  /// How long the app gets to answer AboutToShow before we give up
  static const _aboutToShowTimeout = Duration(seconds: 5);

  void tooglePopover() async {
    popover.togglePopover();
    final menu = item.dbusmenu;
    if (menu == null || !popover.isPopoverShown) {
      return;
    }
    // TODO: 3 this should be done in the service (see #150)
    // We assume an error here is on the client app side, not ours: the call is
    // spec-shaped (we send the id of the item we are about to show, 0 for the
    // root menu) and the app owns both the menu and its reply. Old Chromium /
    // Electron builds never answer AboutToShow for the root item (their root
    // item has no MenuModel, so their handler returns without writing a reply
    // and Chromium's own D-Bus layer turns that into
    // org.freedesktop.DBus.Error.Failed "error occurred in AboutToShow"), and a
    // busy app can simply miss the timeout. Either way the popover still shows
    // the layout we already have, so this is a warning, not an error.
    final menuId = menu.layout.id;
    try {
      await menu.aboutToShow(menu.layout).timeout(_aboutToShowTimeout);
    } catch (e) {
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      service.logger.warning(
        'aboutToShow failed for item "${item.id}" ("${item.title.value}") with menu id $menuId, continuing with the cached layout',
        error: e,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        iconTheme: theme.iconTheme.copyWith(
          size: configuration.iconSizeAdapted,
        ),
      ),
      child: XdgIconTheme(
        data: XdgIconThemeData(
          size: configuration.iconSizeAdapted.round(),
        ),
        child: GestureDetector(
          // TODO: 0 should onTertiaryTap be added to WingedButton? (see #104)
          onTertiaryTapDown: (_) {
            item.secondaryActivate();
          },
          child: WingedButton(
            onTap: (_, _) async {
              if (!item.itemIsMenu) {
                try {
                  await item.primaryActivate();
                } on DBusUnknownMethodException catch (_) {
                  // if activate is not available then assume itemIsMenu is wrong
                  // and this is an only menu item
                  tooglePopover();
                }
              } else {
                tooglePopover();
              }
            },
            onSecondaryTap: (_, _) {
              tooglePopover();
            },
            child: SystemTrayItemIcon(item: item, configuration: configuration),
          ),
        ),
      ),
    );
  }
}

class SystemTrayItemIcon extends StatelessWidget {
  final OrgKdeStatusNotifierItemValues item;
  final SystemTrayConfig configuration;

  const SystemTrayItemIcon({
    super.key,
    required this.item,
    required this.configuration,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: item.status,
      builder: (context, status, _) {
        return switch (status) {
          // TODO: 1 what icon should passive show or should passive be shown? (see #105)
          "Passive" => SystemTrayIcon(
            iconName: item.iconName,
            iconPixmap: item.iconPixmap,
          ),
          "Active" => SystemTrayIcon(
            iconName: item.iconName,
            iconPixmap: item.iconPixmap,
          ),
          "NeedsAttention" => SystemTrayIcon(
            iconName: item.attentionIconName,
            iconPixmap: item.attentionIconPixmap,
          ),
          _ => SystemTrayIcon(
            iconName: item.iconName,
            iconPixmap: item.iconPixmap,
          ),
        };
      },
    );
  }
}

class SystemTrayIcon extends StatelessWidget {
  final DBusValueSignalNotifier<String> iconName;
  final DBusValueSignalNotifier<PixmapIcons> iconPixmap;
  final double? size;

  const SystemTrayIcon({
    super.key,
    required this.iconName,
    required this.iconPixmap,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: iconName,
      builder: (context, path, _) {
        return ValueListenableBuilder(
          valueListenable: iconPixmap,
          builder: (context, data, _) {
            return RawSystemTrayIcon(path: path, data: data, size: size);
          },
        );
      },
    );
  }
}

class RawSystemTrayIcon extends StatelessWidget {
  final String path;
  final PixmapIcons data;
  final double? size;

  const RawSystemTrayIcon({
    super.key,
    required this.path,
    required this.data,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final isAbsolutePath = isAbsolute(path);
    return FzIcon(
      size: size,
      directImageData: [
        if (path.isNotEmpty && isAbsolutePath) AbsolutePathFileImageData(path),
        PixmapIconsImageData(data),
      ],
      iconNames: [
        if (path.isNotEmpty && !isAbsolutePath) path,
      ],
      notFoundBuilder: (context) {
        return IconSpacer(size: size);
      },
    );
  }
}
