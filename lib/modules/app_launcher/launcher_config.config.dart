// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'launcher_config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin LauncherConfigI {
  /// Terminal executable used for applications that request to run in a terminal.
  String? get terminalCommand;

  /// Application icon size. Defaults to the current XDG icon theme size.
  int? get iconSize;
}

class LauncherConfig extends ConfigBaseI
    with LauncherConfigI, LauncherConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'terminalCommand': LauncherConfigBase._terminalCommand,
      'iconSize': LauncherConfigBase._iconSize,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final String? terminalCommand;
  @override
  final int? iconSize;

  LauncherConfig({this.terminalCommand, this.iconSize});

  factory LauncherConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return LauncherConfig(
      terminalCommand: fields['terminalCommand'],
      iconSize: fields['iconSize'],
    );
  }

  @override
  String toString() {
    return '''LauncherConfig(
	terminalCommand = $terminalCommand,
	iconSize = $iconSize
)''';
  }

  @override
  bool operator ==(covariant LauncherConfig other) {
    return terminalCommand == other.terminalCommand &&
        iconSize == other.iconSize;
  }

  @override
  int get hashCode => Object.hashAll([terminalCommand, iconSize]);
}
