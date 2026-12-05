// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'aria2_feather.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin Aria2ConfigI {
  @ConfigDocDefault<bool>(true)
  /// Show the current download speed.
  bool get showDownloadSpeed;

  @ConfigDocDefault<bool>(true)
  /// Show the current upload speed.
  bool get showUploadSpeed;

  @ConfigDocDefault<bool>(false)
  /// Show the number of active downloads.
  bool get showActiveCount;

  @ConfigDocDefault<bool>(false)
  /// Show the number of waiting downloads.
  bool get showWaitingCount;

  @ConfigDocDefault<bool>(false)
  /// Show the number of stopped downloads.
  bool get showStoppedCount;

  @ConfigDocDefault<bool>(false)
  /// Hide counters and speed indicators when their value is zero. Currently not implemented.
  bool get showOnlyNonZeroIndicators;
}

class Aria2Config extends ConfigBaseI with Aria2ConfigI, Aria2ConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'showDownloadSpeed': Aria2ConfigBase._showDownloadSpeed,
      'showUploadSpeed': Aria2ConfigBase._showUploadSpeed,
      'showActiveCount': Aria2ConfigBase._showActiveCount,
      'showWaitingCount': Aria2ConfigBase._showWaitingCount,
      'showStoppedCount': Aria2ConfigBase._showStoppedCount,
      'showOnlyNonZeroIndicators': Aria2ConfigBase._showOnlyNonZeroIndicators,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final bool showDownloadSpeed;
  @override
  final bool showUploadSpeed;
  @override
  final bool showActiveCount;
  @override
  final bool showWaitingCount;
  @override
  final bool showStoppedCount;
  @override
  final bool showOnlyNonZeroIndicators;

  Aria2Config({
    bool? showDownloadSpeed,
    bool? showUploadSpeed,
    bool? showActiveCount,
    bool? showWaitingCount,
    bool? showStoppedCount,
    bool? showOnlyNonZeroIndicators,
  }) : showDownloadSpeed = showDownloadSpeed ?? true,
       showUploadSpeed = showUploadSpeed ?? true,
       showActiveCount = showActiveCount ?? false,
       showWaitingCount = showWaitingCount ?? false,
       showStoppedCount = showStoppedCount ?? false,
       showOnlyNonZeroIndicators = showOnlyNonZeroIndicators ?? false;

  factory Aria2Config.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return Aria2Config(
      showDownloadSpeed: fields['showDownloadSpeed'],
      showUploadSpeed: fields['showUploadSpeed'],
      showActiveCount: fields['showActiveCount'],
      showWaitingCount: fields['showWaitingCount'],
      showStoppedCount: fields['showStoppedCount'],
      showOnlyNonZeroIndicators: fields['showOnlyNonZeroIndicators'],
    );
  }

  @override
  String toString() {
    return '''Aria2Config(
	showDownloadSpeed = $showDownloadSpeed,
	showUploadSpeed = $showUploadSpeed,
	showActiveCount = $showActiveCount,
	showWaitingCount = $showWaitingCount,
	showStoppedCount = $showStoppedCount,
	showOnlyNonZeroIndicators = $showOnlyNonZeroIndicators
)''';
  }

  @override
  bool operator ==(covariant Aria2Config other) {
    return showDownloadSpeed == other.showDownloadSpeed &&
        showUploadSpeed == other.showUploadSpeed &&
        showActiveCount == other.showActiveCount &&
        showWaitingCount == other.showWaitingCount &&
        showStoppedCount == other.showStoppedCount &&
        showOnlyNonZeroIndicators == other.showOnlyNonZeroIndicators;
  }

  @override
  int get hashCode => Object.hashAll([
    showDownloadSpeed,
    showUploadSpeed,
    showActiveCount,
    showWaitingCount,
    showStoppedCount,
    showOnlyNonZeroIndicators,
  ]);
}
