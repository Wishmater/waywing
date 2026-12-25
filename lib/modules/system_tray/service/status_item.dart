import "dart:async";

import "package:dbus/dbus.dart";
import "package:flutter/foundation.dart";
import "package:tronco/tronco.dart";
import "package:waywing/modules/system_tray/service/menu.dart";
import "package:waywing/modules/system_tray/service/spec/idbus_menu.dart";
import "package:waywing/modules/system_tray/service/spec/istatus_notifier_item.dart";

class Pixmap {
  final int width;
  final int height;
  final Iterable<int> data;

  const Pixmap(this.width, this.height, this.data);
  const Pixmap.empty() : width = 0, height = 0, data = const [];

  factory Pixmap.fromDBusData(List<DBusValue> values) {
    return Pixmap(values[0].asInt32(), values[1].asInt32(), values[2].asByteArray());
  }

  @override
  String toString() {
    return "Pixmap(width: $width height: $height)";
  }
}

class PixmapIcons {
  final List<Pixmap> icons;

  const PixmapIcons(this.icons);
  const PixmapIcons.empty() : icons = const [];

  factory PixmapIcons.fromDBusData(List<List<DBusValue>> values) {
    final response = PixmapIcons([]);
    for (final value in values) {
      response.icons.add(Pixmap.fromDBusData(value));
    }
    return response;
  }

  @override
  bool operator ==(covariant PixmapIcons other) {
    return icons == other.icons;
  }

  @override
  int get hashCode => icons.hashCode;

  @override
  String toString() {
    return "PixmapIcons($icons)";
  }
}

class OrgKdeStatusNotifierItemToolTip {
  /// Tooltip title
  final String title;

  /// Descriptive text for this tooltip. It can contain also a subset of the HTML markup language
  final String description;

  /// Freedesktop-compliant name for an icon.
  final String iconName;

  /// icon image data
  final PixmapIcons iconData;

  const OrgKdeStatusNotifierItemToolTip({
    required this.title,
    required this.description,
    required this.iconName,
    required this.iconData,
  });

  const OrgKdeStatusNotifierItemToolTip.empty()
    : title = "",
      description = "",
      iconName = "",
      iconData = const PixmapIcons.empty();

  factory OrgKdeStatusNotifierItemToolTip.fromDBusData(List<DBusValue> values) {
    return OrgKdeStatusNotifierItemToolTip(
      iconName: values[0].asString(),
      iconData: PixmapIcons.fromDBusData(values[1].asArray().map((e) => e.asStruct()).toList()),
      title: values[2].asString(),
      description: values[3].asString(),
    );
  }
}

/// {@template IconData}
/// Icon data can be transferred over the bus by a particular serialization of their data,
/// capable of representing multiple resolutions of the same image or a brief aimation of images
/// of the same size.
///
/// Icons are transferred in an array of raw image data structures of dbus signature a(iiay)
/// whith each one describing the width, height, and image data respectively.
/// The data is represented in ARGB32 format and is in the network byte order,
/// to make easy the communication over the network between little and big endian machines.
/// {@endtemplate}

/// Reactive view of a `org.kde.StatusNotifierItem`.
///
/// Only [id] is required. Every other value read during [initFields] has a
/// fallback, so a slow application or an unimplemented property doesn't cost the
/// whole tray item. Values backed by a [DBusValueSignalNotifier] are optional by
/// nature: they start empty and update on their own.
class OrgKdeStatusNotifierItemValues {
  /// It's a name that should be unique for this application and consistent between sessions,
  /// such as the application name itself.
  ///
  /// Required: it is the item's identity in the feather registry, so an item that
  /// can't be read here is dropped instead of being added with an empty id.
  late final String id;

  /// It's a name that describes the application, it can be more descriptive than Id.
  late final DBusValueSignalNotifier<String> title;

  /// Describes the status of this item or of the associated application.
  ///
  /// The allowed values for the Status property are:
  ///
  /// Passive: The item doesn't convey important information to the user,
  /// it can be considered an "idle" status and is likely that visualizations
  /// will chose to hide it.
  ///
  /// Active: The item is active, is more important that the item will be shown
  /// in some way to the user.
  ///
  /// NeedsAttention: The item carries really important information for the user,
  /// such as battery charge running out and is wants to incentive the direct user
  /// intervention. Visualizations should emphasize in some way the items with
  /// NeedsAttention status.
  late final DBusValueSignalNotifier<String> status;

  /// Describes the category of this item.
  ///
  /// The allowed values for the Category property are:
  ///
  /// ApplicationStatus: The item describes the status of a generic application,
  /// for instance the current state of a media player. In the case where the category
  /// of the item can not be known, such as when the item is being proxied from another
  /// incompatible or emu system, ApplicationStatus can be used a sensible default fallback.
  ///
  /// Communications: The item describes the status of communication oriented applications,
  /// like an instant messenger or an email client.
  ///
  /// SystemServices: The item describes services of the system not seen as a stand alone
  /// application by the user, such as an indicator for the activity of a disk indexing service.
  ///
  /// Hardware: The item describes the state and control of a particular hardware, such as an
  /// indicator of the battery charge or sound card volume control.
  ///
  /// Optional: falls back to [ApplicationStatus], it is only a display hint.
  late final String category;

  /// It's the windowing-system dependent identifier for a window,
  /// the application can chose one of its windows to be available through
  /// this property or just set 0 if it's not interested.
  ///
  /// Optional: falls back to 0, nothing reads it yet.
  late final int windowsId;

  /// The StatusNotifierItem can carry an icon that can be used by the visualization to
  /// identify the item.
  ///
  /// An icon can either be identified by its Freedesktop-compliant icon name,
  /// carried by this property of by the icon data itself, carried by the property IconPixmap.
  /// Visualizations are encouraged to prefer icon names over icon pixmaps if both are available
  late final DBusValueSignalNotifier<String> iconName;

  /// Carries an ARGB32 binary representation of the icon
  ///
  /// {@macro IconData}
  late final DBusValueSignalNotifier<PixmapIcons> iconPixmap;

  /// The Freedesktop-compliant name of an icon. This can be used by the visualization to
  /// indicate extra state information, for instance as an overlay for the main icon.
  late final DBusValueSignalNotifier<String> overlayIconName;

  /// ARGB32 binary representation of the overlay icon.
  ///
  /// {@macro IconData}
  late final DBusValueSignalNotifier<PixmapIcons> overlayIconPixmap;

  /// The Freedesktop-compliant name of an icon. this can be used by the visualization
  /// to indicate that the item is in RequestingAttention state.
  late final DBusValueSignalNotifier<String> attentionIconName;

  /// ARGB32 binary representation of the requesting attention icon describe in the previous paragraph.
  ///
  /// {@macro IconData}
  late final DBusValueSignalNotifier<PixmapIcons> attentionIconPixmap;

  /// An item can also specify an animation associated to the RequestingAttention state.
  /// This should be either a Freedesktop-compliant icon name or a full path.
  /// The visualization can chose between the movie or AttentionIconPixmap
  /// (or using neither of those) at its discretion.
  late final DBusValueSignalNotifier<String> attentionMovieName;

  /// Data structure that describes extra information associated to this item,
  /// that can be visualized for instance by a tooltip (or by any other mean the
  /// visualization consider appropriate
  ///
  /// Optional: a malformed tooltip is logged and ignored, it never affects the item.
  late final DBusValueSignalNotifier<OrgKdeStatusNotifierItemToolTip> tooltip;

  /// Last successfully parsed tooltip, kept so a malformed update doesn't clear it
  OrgKdeStatusNotifierItemToolTip _lastTooltip = const OrgKdeStatusNotifierItemToolTip.empty();

  /// The item only support the context menu, the visualization should prefer
  /// showing the menu or sending ContextMenu() instead of Activate
  /// (Active is a method on NotifierStatusItem)
  ///
  /// Optional: falls back to false, it only changes how clicks are handled.
  late final bool itemIsMenu;

  /// DBus path to an object which should implement the com.canonical.dbusmenu interface
  ///
  /// Optional: falls back to an empty path, which leaves the item without a popover.
  late final DBusObjectPath menu;

  DBusMenuValues? dbusmenu;

  /// Generic property changes, subscribed because some apps announce updates
  /// only through `PropertiesChanged` instead of the `New*` signals.
  StreamSubscription<DBusPropertiesChangedSignal>? _propertiesSubscription;

  final OrgKdeStatusNotifierItem statusNotifierItem;

  Future<void>? _initialized;
  bool? _initializationFailed;
  /// Whether a required value ([id]) couldn't be read, so the item is unusable
  /// and the host should drop it instead of adding it to the tray
  bool get failed => _initializationFailed ?? false;

  final Logger _logger;

  /// Stable, app-unique identifier for this item, assigned when it is added to
  /// the host. Built as `<appId>:<item.id>` (or `<item.id>` when the app
  /// identity cannot be resolved) and disambiguated with a `#N` suffix if two
  /// live items collide.
  ///
  /// Use this single ID for Flutter keys/component identity and for future
  /// persisted per-item state (planned manual sorting and hiding features).
  late String uniqueId;

  final String originalPath;

  OrgKdeStatusNotifierItemValues(this.statusNotifierItem, this._logger, this.originalPath) {
    _logger.debug("create OrgKdeStatusNotifierItemValues");

    title = DBusValueSignalNotifier(
      "",
      statusNotifierItem.getTitle,
      statusNotifierItem.newTitle,
      _logger,
      "Title",
    );

    iconName = DBusValueSignalNotifier(
      "",
      statusNotifierItem.getIconName,
      statusNotifierItem.newIcon,
      _logger,
      "IconName",
    );
    iconPixmap = DBusValueSignalNotifier(
      const PixmapIcons.empty(),
      () async {
        final data = await statusNotifierItem.getIconPixmap();
        return PixmapIcons.fromDBusData(data);
      },
      statusNotifierItem.newIcon,
      _logger,
      "IconPixmap",
    );

    attentionIconName = DBusValueSignalNotifier(
      "",
      statusNotifierItem.getAttentionIconName,
      statusNotifierItem.newAttentionIcon,
      _logger,
      "AttentionIconName",
    );
    attentionIconPixmap = DBusValueSignalNotifier(
      PixmapIcons.empty(),
      () async {
        final data = await statusNotifierItem.getAttentionIconPixmap();
        return PixmapIcons.fromDBusData(data);
      },
      statusNotifierItem.newAttentionIcon,
      _logger,
      "AttentionIconPixmap",
    );
    attentionMovieName = DBusValueSignalNotifier(
      "",
      statusNotifierItem.getAttentionMovieName,
      statusNotifierItem.newAttentionIcon,
      _logger,
      "AttentionMovieName",
    );

    overlayIconName = DBusValueSignalNotifier(
      "",
      statusNotifierItem.getOverlayIconName,
      statusNotifierItem.newOverlayIcon,
      _logger,
      "OverlayIconName",
    );
    overlayIconPixmap = DBusValueSignalNotifier(
      PixmapIcons.empty(),
      () async {
        final data = await statusNotifierItem.getOverlayIconPixmap();
        return PixmapIcons.fromDBusData(data);
      },
      statusNotifierItem.newOverlayIcon,
      _logger,
      "OverlayIconPixmap",
    );

    tooltip = DBusValueSignalNotifier(
      OrgKdeStatusNotifierItemToolTip.empty(),
      () async {
        final data = await statusNotifierItem.getToolTip();
        try {
          _lastTooltip = OrgKdeStatusNotifierItemToolTip.fromDBusData(data);
        } catch (e, st) {
          // Tooltips are optional: a malformed one must not drop the item nor cancel the subscription
          _logger.error("[Tooltip] failed to parse tooltip", error: e, stackTrace: st);
        }
        return _lastTooltip;
      },
      statusNotifierItem.newToolTip,
      _logger,
      "Tooltip",
    );

    status = DBusValueSignalNotifier("", statusNotifierItem.getStatus, statusNotifierItem.newStatus, _logger, "Status");
    _listenToProperties();
    initFields();
  }

  /// Every read gets this long to answer before falling back to a default
  static const _initTimeout = Duration(seconds: 2);

  Future<void> initFields() {
    return _initialized ??= _initFields();
  }

  /// Reads every value in parallel, each one with its own timeout.
  ///
  /// Only [id] is required: if it can't be read the item is marked [failed] and
  /// the host drops it. Everything else gets the fallback documented on its field.
  Future<void> _initFields() async {
    final idOk = _initId();
    await Future.wait([
      _initOptional("Category", statusNotifierItem.getCategory, "ApplicationStatus", (v) => category = v),
      _initOptional("WindowId", statusNotifierItem.getWindowId, 0, (v) => windowsId = v),
      _initOptional("ItemIsMenu", statusNotifierItem.getItemIsMenu, false, (v) => itemIsMenu = v),
      _initMenu(),
    ]);
    _initializationFailed = !(await idOk);
  }

  Future<bool> _initId() async {
    try {
      id = await statusNotifierItem.getId().timeout(_initTimeout);
      return true;
    } catch (e, st) {
      _logger.error("Failed to read Id, dropping item", error: e, stackTrace: st);
      return false;
    }
  }

  Future<void> _initOptional<T>(String name, Future<T> Function() fetch, T fallback, void Function(T) assign) async {
    try {
      assign(await fetch().timeout(_initTimeout));
    } catch (e, st) {
      _logger.warning("Failed to read $name, using fallback", error: e, stackTrace: st);
      assign(fallback);
    }
  }

  Future<void> _initMenu() async {
    DBusObjectPath? path;
    try {
      path = await statusNotifierItem.getMenu().timeout(_initTimeout);
      if (path.value.isNotEmpty) {
        dbusmenu = DBusMenuValues(
          ComCanonicalDbusmenu(statusNotifierItem.client, statusNotifierItem.name, path: path),
          _logger,
        );
      }
    } catch (e, st) {
      _logger.warning("Failed to read Menu, item will have no popover", error: e, stackTrace: st);
      path = null;
    }
    menu = path ?? DBusObjectPath.unchecked("");
  }

  /// Some apps announce changes only through `org.freedesktop.DBus.Properties.PropertiesChanged`
  /// instead of (or in addition to) the `New*` signals, so refresh whatever they list.
  void _listenToProperties() {
    final refreshers = <String, void Function()>{
      "Title": title.refresh,
      "Status": status.refresh,
      "IconName": iconName.refresh,
      "IconPixmap": iconPixmap.refresh,
      "AttentionIconName": attentionIconName.refresh,
      "AttentionIconPixmap": attentionIconPixmap.refresh,
      "AttentionMovieName": attentionMovieName.refresh,
      "OverlayIconName": overlayIconName.refresh,
      "OverlayIconPixmap": overlayIconPixmap.refresh,
      "ToolTip": tooltip.refresh,
    };
    _propertiesSubscription = statusNotifierItem.propertiesChanged.listen(
      (signal) {
        if (signal.propertiesInterface != "org.kde.StatusNotifierItem") {
          return;
        }
        final changed = {...signal.changedProperties.keys, ...signal.invalidatedProperties};
        for (final property in changed) {
          refreshers[property]?.call();
        }
      },
      onError: (e, st) {
        _logger.debug("Failed to process PropertiesChanged", error: e, stackTrace: st);
      },
    );
  }

  void dispose() {
    _propertiesSubscription?.cancel();
    title.dispose();
    iconName.dispose();
    iconPixmap.dispose();
    attentionIconName.dispose();
    attentionIconPixmap.dispose();
    attentionMovieName.dispose();
    overlayIconName.dispose();
    overlayIconPixmap.dispose();
    tooltip.dispose();
    status.dispose();
    dbusmenu?.dispose();
  }

  Future<void> primaryActivate() {
    return statusNotifierItem.callActivate(0, 0);
  }

  Future<void> secondaryActivate() {
    return statusNotifierItem.callSecondaryActivate(0, 0);
  }
}

class DBusValueSignalNotifier<T> extends ChangeNotifier implements ValueListenable<T> {
  @override
  T get value => _value;
  T _value;

  final FutureOr<T> Function() callback;

  final Logger _logger;
  final String _debugLabel;

  late final StreamSubscription<DBusSignal> subscription;

  bool _disposed = false;

  DBusValueSignalNotifier(
    this._value,
    this.callback,
    Stream<DBusSignal> signalStream,
    this._logger, [
    this._debugLabel = "",
  ]) {
    subscription = signalStream.listen((_) => _refresh());

    Future.sync(callback)
        .then((newValue) {
          if (_value != newValue) {
            _value = newValue;
            _logger.trace("[$_debugLabel] recieve new value $_value");
            notifyListeners();
          }
        })
        .onError((e, st) {
          if (e is DBusUnknownPropertyException || e is DBusInvalidArgsException || e is DBusFailedException) {
            // DBusFailedException covers the Chromium/Electron "error occurred in Get" quirk described above.
            _logger.debug("[$_debugLabel] Error calling method: ", error: e);
          } else {
            _logger.error("[$_debugLabel] Error calling method: ", error: e, stackTrace: st);
          }
        });
  }

  /// Re-reads the property from the remote object, as if its signal had fired.
  ///
  /// Used for updates that arrive through other means, like the generic
  /// `org.freedesktop.DBus.Properties.PropertiesChanged` signal.
  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    try {
      final newValue = await callback();
      _value = newValue;
      _logger.trace("[$_debugLabel] recieve new value $_value");
      if (_disposed) {
        return;
      }
      notifyListeners();
    } on DBusUnknownPropertyException catch (e) {
      _logger.debug("[$_debugLabel] Error calling method: ", error: e);
    } on DBusInvalidArgsException catch (e) {
      _logger.debug("[$_debugLabel] Error calling method: ", error: e);
    } on DBusFailedException catch (e) {
      // Chromium/Electron apps (e.g. Discord) answer Get for properties they don't
      // implement with org.freedesktop.DBus.Error.Failed "error occurred in Get"
      // instead of UnknownProperty, like IconName when they only provide IconPixmap.
      _logger.debug("[$_debugLabel] Error calling method: ", error: e);
    } catch (e, st) {
      _logger.error(
        "[$_debugLabel] Error calling method. Canceling subscrption, value will recieve no more updates",
        error: e,
        stackTrace: st,
      );
      subscription.cancel();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    subscription.cancel();
    super.dispose();
  }
}
