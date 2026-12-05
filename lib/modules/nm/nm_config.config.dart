// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, type=info, type=warning

part of 'nm_config.dart';

// **************************************************************************
// ConfigGenerator
// **************************************************************************

mixin NetworkManagerConfigI {
  @ConfigDocDefault<bool>(false)
  /// Show the active connection name next to the network icon.
  bool get showConnectionNameIndicator;

  @ConfigDocDefault<bool>(false)
  /// Show upload throughput.
  bool get showUploadIndicator;

  @ConfigDocDefault<bool>(false)
  /// Show download throughput.
  bool get showDownloadIndicator;

  @ConfigDocDefault<bool>(true)
  /// Show a combined throughput indicator.
  bool get showThroughputIndicator;

  @ConfigDocDefault<List<String>>(<String>[])
  /// NetworkManager device types to exclude, for example `"loopback"`.
  List<String> get excludedDeviceTypes;
}

class NetworkManagerConfig extends ConfigBaseI
    with NetworkManagerConfigI, NetworkManagerConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'showConnectionNameIndicator':
          NetworkManagerConfigBase._showConnectionNameIndicator,
      'showUploadIndicator': NetworkManagerConfigBase._showUploadIndicator,
      'showDownloadIndicator': NetworkManagerConfigBase._showDownloadIndicator,
      'showThroughputIndicator':
          NetworkManagerConfigBase._showThroughputIndicator,
      'excludedDeviceTypes': NetworkManagerConfigBase._excludedDeviceTypes,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final bool showConnectionNameIndicator;
  @override
  final bool showUploadIndicator;
  @override
  final bool showDownloadIndicator;
  @override
  final bool showThroughputIndicator;
  @override
  final List<String> excludedDeviceTypes;

  NetworkManagerConfig({
    bool? showConnectionNameIndicator,
    bool? showUploadIndicator,
    bool? showDownloadIndicator,
    bool? showThroughputIndicator,
    List<String>? excludedDeviceTypes,
  }) : showConnectionNameIndicator = showConnectionNameIndicator ?? false,
       showUploadIndicator = showUploadIndicator ?? false,
       showDownloadIndicator = showDownloadIndicator ?? false,
       showThroughputIndicator = showThroughputIndicator ?? true,
       excludedDeviceTypes = excludedDeviceTypes ?? <String>[];

  factory NetworkManagerConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return NetworkManagerConfig(
      showConnectionNameIndicator: fields['showConnectionNameIndicator'],
      showUploadIndicator: fields['showUploadIndicator'],
      showDownloadIndicator: fields['showDownloadIndicator'],
      showThroughputIndicator: fields['showThroughputIndicator'],
      excludedDeviceTypes: fields['excludedDeviceTypes'],
    );
  }

  @override
  String toString() {
    return '''NetworkManagerConfig(
	showConnectionNameIndicator = $showConnectionNameIndicator,
	showUploadIndicator = $showUploadIndicator,
	showDownloadIndicator = $showDownloadIndicator,
	showThroughputIndicator = $showThroughputIndicator,
	excludedDeviceTypes = $excludedDeviceTypes
)''';
  }

  @override
  bool operator ==(covariant NetworkManagerConfig other) {
    return showConnectionNameIndicator == other.showConnectionNameIndicator &&
        showUploadIndicator == other.showUploadIndicator &&
        showDownloadIndicator == other.showDownloadIndicator &&
        showThroughputIndicator == other.showThroughputIndicator &&
        excludedDeviceTypes == other.excludedDeviceTypes;
  }

  @override
  int get hashCode => Object.hashAll([
    showConnectionNameIndicator,
    showUploadIndicator,
    showDownloadIndicator,
    showThroughputIndicator,
    excludedDeviceTypes,
  ]);
}

mixin NetworkManagerServiceConfigI {
  @ConfigDocDefault<List<String>>(<String>[])
  /// NetworkManager device types that are hidden from all network indicators.
  List<String> get excludedDeviceTypes;
}

class NetworkManagerServiceConfig extends ConfigBaseI
    with NetworkManagerServiceConfigI, NetworkManagerServiceConfigBase {
  static const BlockSchema staticSchema = BlockSchema(
    fields: {
      'excludedDeviceTypes':
          NetworkManagerServiceConfigBase._excludedDeviceTypes,
    },
  );

  static BlockSchema get schema => staticSchema;

  @override
  final List<String> excludedDeviceTypes;

  NetworkManagerServiceConfig({List<String>? excludedDeviceTypes})
    : excludedDeviceTypes = excludedDeviceTypes ?? <String>[];

  factory NetworkManagerServiceConfig.fromBlock(BlockData data) {
    Map<String, dynamic> fields = data.fields.map(
      (k, v) => MapEntry(k.value, v),
    );
    return NetworkManagerServiceConfig(
      excludedDeviceTypes: fields['excludedDeviceTypes'],
    );
  }

  @override
  String toString() {
    return '''NetworkManagerServiceConfig(
	excludedDeviceTypes = $excludedDeviceTypes
)''';
  }

  @override
  bool operator ==(covariant NetworkManagerServiceConfig other) {
    return excludedDeviceTypes == other.excludedDeviceTypes;
  }

  @override
  int get hashCode => Object.hashAll([excludedDeviceTypes]);
}
