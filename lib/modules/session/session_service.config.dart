// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'session_service.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin SessionServiceConfigI {
  /// Command and arguments used to lock the screen. When unset, the systemd
  /// integration is used.
  List<String>? get lockCommand;

  /// Command and arguments used to put the device to sleep. When unset, the
  /// systemd integration is used.
  List<String>? get sleepCommand;

  /// Command and arguments used to reboot the device. When unset, the systemd
  /// integration is used.
  List<String>? get rebootCommand;

  /// Command and arguments used to shut the device down. When unset, the
  /// systemd integration is used.
  List<String>? get poweroffCommand;
}

class SessionServiceConfig extends ConfigBaseI
    with SessionServiceConfigI, SessionServiceConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'lockCommand': SessionServiceConfigBase._lockCommand,
      'sleepCommand': SessionServiceConfigBase._sleepCommand,
      'rebootCommand': SessionServiceConfigBase._rebootCommand,
      'poweroffCommand': SessionServiceConfigBase._poweroffCommand,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final List<String>? lockCommand;
  @override
  final List<String>? sleepCommand;
  @override
  final List<String>? rebootCommand;
  @override
  final List<String>? poweroffCommand;

  SessionServiceConfig({
    this.lockCommand,
    this.sleepCommand,
    this.rebootCommand,
    this.poweroffCommand,
  });

  factory SessionServiceConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return SessionServiceConfig(
      lockCommand: fields['lockCommand'],
      sleepCommand: fields['sleepCommand'],
      rebootCommand: fields['rebootCommand'],
      poweroffCommand: fields['poweroffCommand'],
    );
  }

  @override
  String toString() {
    return '''SessionServiceConfig(
	lockCommand = $lockCommand,
	sleepCommand = $sleepCommand,
	rebootCommand = $rebootCommand,
	poweroffCommand = $poweroffCommand
)''';
  }

  @override
  bool operator ==(covariant SessionServiceConfig other) {
    return lockCommand == other.lockCommand &&
        sleepCommand == other.sleepCommand &&
        rebootCommand == other.rebootCommand &&
        poweroffCommand == other.poweroffCommand;
  }

  @override
  int get hashCode => Object.hashAll([
    lockCommand,
    sleepCommand,
    rebootCommand,
    poweroffCommand,
  ]);
}
