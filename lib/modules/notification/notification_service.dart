import "dart:async";
import "dart:io";

import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:dbus/dbus.dart";
import "package:flutter/material.dart" hide Notification;
import "package:flutter/foundation.dart";
import "package:hive_ce/hive.dart";
import "package:waywing/core/server.dart";
import "package:waywing/core/service.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/modules/notification/spec/notifications.dart";
import "package:waywing/modules/notification/notification_models.dart";
import "package:waywing/util/bindings.dart";
import "package:waywing/util/derived_value_notifier.dart";
import "package:tronco/tronco.dart" as tronco;
import "package:waywing/util/search_sound.dart";

part "notification_service.config.dart";

class NotificationsService extends Service<NotificationsServiceConfig> {
  NotificationsService._();

  late final ValueNotifier<NotificationsStatus> status = ValueNotifier(NotificationsStatus.active);
  late final FreedesktopNotificationsServer server;
  late final DBusClient client;
  late final ActiveNotificationsList activeNotifications;

  final ManualNotifier storedNotificationChange = ManualNotifier();

  static const String dbusName = "org.freedesktop.Notifications";
  static final DBusObjectPath dbusPath = DBusObjectPath("/org/freedesktop/Notifications");

  static registerService(RegisterServiceCallback registerService) {
    registerService<NotificationsService, NotificationsServiceConfig>(
      ServiceRegistration(
        constructor: NotificationsService._,
        schemaBuilder: () => NotificationsServiceConfig.schema,
        configBuilder: NotificationsServiceConfig.fromBlock,
      ),
    );
  }

  @override
  late final Map<String, WaywingAction>? actions = {
    "setActive": WaywingAction(
      "Set notifications status to active (show notifications and play sounds)",
      (request, _) {
        status.value = NotificationsStatus.active;
        return WaywingResponse.ok();
      },
    ),
    "setSilenced": WaywingAction(
      "Set notifications status to silenced (show notifications but don't play sounds)",
      (request, _) {
        status.value = NotificationsStatus.silenced;
        return WaywingResponse.ok();
      },
    ),
    "setDnd": WaywingAction(
      "Set notifications status to do not disturb (don't show notifications or play sounds)",
      (request, _) {
        status.value = NotificationsStatus.dnd;
        return WaywingResponse.ok();
      },
    ),
    "toggleSilenced": WaywingAction(
      "Toggle notifications status between active and silenced (show notifications but don't play sounds)",
      (request, _) {
        if (status.value == NotificationsStatus.silenced) {
          status.value = NotificationsStatus.active;
        } else {
          status.value = NotificationsStatus.silenced;
        }
        return WaywingResponse.ok();
      },
    ),
    "toggleDnd": WaywingAction(
      "Toggle notifications status between active and do not disturb (don't show notifications or play sounds)",
      (request, _) {
        if (status.value == NotificationsStatus.dnd) {
          status.value = NotificationsStatus.active;
        } else {
          status.value = NotificationsStatus.dnd;
        }
        return WaywingResponse.ok();
      },
    ),
  };

  @override
  Future<void> init() async {
    Hive.registerAdapter(NotificationsHiveAdapter());
    await Hive.openBox<Notification>("NotificationServer");

    client = DBusClient.session();
    server = FreedesktopNotificationsServer(
      logger: logger.clone(properties: [...logger.defaultProperties, tronco.StringProperty("Server")]),
      path: dbusPath,
    );
    await client.registerObject(server);
    final resp = await client.requestName(
      dbusName,
      flags: {DBusRequestNameFlag.doNotQueue},
    );
    switch (resp) {
      case DBusRequestNameReply.primaryOwner:
      case DBusRequestNameReply.alreadyOwner:
        break;
      case DBusRequestNameReply.exists:
        throw Exception("could not request name $dbusName");
      case DBusRequestNameReply.inQueue:
        throw StateError("unreachable: flag doNotQueue was added");
    }
    activeNotifications = ActiveNotificationsList(this, server);

    server.storedNotifiactionChange.listen((_) {
      storedNotificationChange.manualNotifyListeners();
    });
  }

  @override
  Future<void> dispose() async {
    server.dispose();
    await client.close();
  }

  // TODO: 2 make this implicit and remove it from the public API (see #28)
  Future<void> emitActivationToken(Notification notification) async {
    final token = await ActivationBindings.getActivationToken(-1); // TODO: 0 create the token for the real view id (see #52)
    await server.emitActivationToken(notification, token);
  }

  void closeNotification(Notification notification) {
    server.removeNotification(notification.id, NotificationsCloseReason.user);
  }

  Future<void> closeAllNotifications() async {
    for (final notification in server.storedNotifications.values) {
      server.removeStoredNotification(notification.id);
    }
    storedNotificationChange.manualNotifyListeners();
  }

  Future<void> emitNotificationReplied(Notification notification, String text) async {
    await server.emitSignal("org.freedesktop.Notifications", "NotificationReplied", [
      DBusUint32(notification.id),
      DBusString(text),
    ]);
  }

  late final Map<String, DateTime> _lastAppSound = {};

  Future<void> playSound(Notification notification) async {
    if (status.value != NotificationsStatus.active) {
      return;
    }
    String? sound;
    if (notification.hints.soundFile case final file?) {
      sound = file;
    } else if (notification.hints.soundName case final name?) {
      // TODO: 3 get sound theme from gsetting? (see #156)
      sound = await SearchSound.lookup(name);
    } else if (config.defaultSoundFile case final file?) {
      sound = file;
    }
    if (sound == null) {
      return;
    }
    if (_lastAppSound[notification.appName] case final lastSound?) {
      if (DateTime.now().difference(lastSound) < config.soundCooldown) {
        // this line makes it so that if the app keeps spamming notifications in an interval
        // leess than config.cooldown, the sound will never be played again
        _lastAppSound[notification.appName] = DateTime.now();
        return;
      }
    }
    // TODO: 1 should we use something other than .appName to identify app? (see #157)
    _lastAppSound[notification.appName] = DateTime.now();
    final volume = (config.soundVolumeFloat * 65536).round().clamp(0, 65536);
    unawaited(
      Process.run("paplay", ["--volume=$volume", sound])
          .then((result) {
            if (result.exitCode != 0) {
              logger.warning(
                "paplay failed for notification sound $sound",
                error: result.stderr,
              );
            }
          })
          .catchError((Object error, StackTrace stackTrace) {
            logger.warning(
              "failed to play notification sound $sound",
              error: error,
              stackTrace: stackTrace,
            );
          }),
    );
  }
}

class ActiveNotificationsList {
  final NotificationsService service;
  final ValueListenable<List<ValueNotifier<Notification>>> notifications;

  ActiveNotificationsList(this.service, FreedesktopNotificationsServer server)
    : notifications = ManualValueNotifier(
        server.activeNotifications.values.map((e) => NotificationValueNotifier(e)).toList(),
      ) {
    server.notificationChanged.listen((id) {
      for (int i = 0; i < notifications.value.length; i++) {
        final notification = notifications.value[i];
        if (notification.value.id == id) {
          final newNotification = server.activeNotifications[id];

          /// Change notification event is async, which means that when we get the event the notification
          /// could be already deleted. Having a null assert is fine must of the time... but i do managed
          /// to get an `Null check operator used on a null value` error after my laptop wake up from sleep
          if (newNotification != null) {
            notification.value = newNotification;
          } else {
            notifications.value.removeAt(i);
          }
          break;
        }
      }
    });

    server.notificationCreated.listen((notification) {
      notifications.value.add(NotificationValueNotifier(notification));
      (notifications as ManualValueNotifier).manualNotifyListeners();

      if (!(notification.hints.suppressSound ?? false)) {
        service.playSound(notification);
      }
    });

    server.notificationRemoved.listen((id) {
      int index = -1;
      for (int i = 0; i < notifications.value.length; i++) {
        final notification = notifications.value[i];
        if (notification.value.id == id) {
          index = i;
          break;
        }
      }
      if (index == -1) {
        return;
      }
      notifications.value.removeAt(index);
      (notifications as ManualValueNotifier).manualNotifyListeners();
    });
  }
}

class NotificationServiceInheritedWidget extends InheritedWidget {
  final NotificationsService service;

  const NotificationServiceInheritedWidget({super.key, required super.child, required this.service});

  static NotificationsService of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<NotificationServiceInheritedWidget>()!.service;
  }

  @override
  bool updateShouldNotify(covariant NotificationServiceInheritedWidget oldWidget) {
    return oldWidget.service != service;
  }
}

class NotificationValueNotifier extends ValueNotifier<Notification> {
  NotificationValueNotifier(super.value);

  @override
  int get hashCode => value.id;
  @override
  bool operator ==(Object other) {
    if (other is NotificationValueNotifier) return value.id == other.value.id;
    return super == other;
  }
}

enum NotificationsStatus {
  active,
  silenced,
  dnd, // do not disturb
}

/// freedesktop notification server and sound settings.
@Config(documentationName: "NotificationsService")
mixin NotificationsServiceConfigBase on NotificationsServiceConfigI {
  // https://notificationsounds.com/

  /// Sound file played for notifications that do not specify their own sound.
  static const _defaultSoundFile = StringField(nullable: true);

  /// Minimum time between repeated sounds for the same application.
  static const _soundCooldown = DurationField(defaultTo: Duration(minutes: 1));

  /// Notification sound volume between 0 and 100.
  static const _soundVolume = IntegerNumberField(defaultTo: 100);
  late final soundVolumeFloat = soundVolume / 100;
}
