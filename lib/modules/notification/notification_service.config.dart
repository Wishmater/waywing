// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'notification_service.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin NotificationsServiceConfigI {
  /// Sound file played for notifications that do not specify their own sound.
  String? get defaultSoundFile;

  @ConfigDocDefault<Duration>(Duration(minutes: 1))
  /// Minimum time between repeated sounds for the same application.
  Duration get soundCooldown;

  @ConfigDocDefault<int>(100)
  /// Notification sound volume between 0 and 100.
  int get soundVolume;
}

class NotificationsServiceConfig extends ConfigBaseI
    with NotificationsServiceConfigI, NotificationsServiceConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'defaultSoundFile': NotificationsServiceConfigBase._defaultSoundFile,
      'soundCooldown': NotificationsServiceConfigBase._soundCooldown,
      'soundVolume': NotificationsServiceConfigBase._soundVolume,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final String? defaultSoundFile;
  @override
  final Duration soundCooldown;
  @override
  final int soundVolume;

  NotificationsServiceConfig({
    this.defaultSoundFile,
    Duration? soundCooldown,
    int? soundVolume,
  }) : soundCooldown = soundCooldown ?? Duration(minutes: 1),
       soundVolume = soundVolume ?? 100;

  factory NotificationsServiceConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return NotificationsServiceConfig(
      defaultSoundFile: fields['defaultSoundFile'],
      soundCooldown: fields['soundCooldown'],
      soundVolume: fields['soundVolume'],
    );
  }

  @override
  String toString() {
    return '''NotificationsServiceConfig(
	defaultSoundFile = $defaultSoundFile,
	soundCooldown = $soundCooldown,
	soundVolume = $soundVolume
)''';
  }

  @override
  bool operator ==(covariant NotificationsServiceConfig other) {
    return defaultSoundFile == other.defaultSoundFile &&
        soundCooldown == other.soundCooldown &&
        soundVolume == other.soundVolume;
  }

  @override
  int get hashCode =>
      Object.hashAll([defaultSoundFile, soundCooldown, soundVolume]);
}
