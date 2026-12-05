import "package:config/config.dart";
import "package:config_gen/config_gen.dart";

part "nm_config.config.dart";

/// Network status indicators backed by NetworkManager.
@Config(documentationName: "NetworkManager")
mixin NetworkManagerConfigBase on NetworkManagerConfigI {
  /// Show the active connection name next to the network icon.
  static const _showConnectionNameIndicator = BooleanField(defaultTo: false);

  /// Show upload throughput.
  static const _showUploadIndicator = BooleanField(defaultTo: false);

  /// Show download throughput.
  static const _showDownloadIndicator = BooleanField(defaultTo: false);

  /// Show a combined throughput indicator.
  static const _showThroughputIndicator = BooleanField(defaultTo: true);

  /// NetworkManager device types to exclude, for example `"loopback"`.
  static const _excludedDeviceTypes = ListField(StringField(), defaultTo: <String>[]);
}

/// NetworkManager service settings.
@Config(documentationName: "NetworkManagerService")
mixin NetworkManagerServiceConfigBase on NetworkManagerServiceConfigI {
  /// NetworkManager device types that are hidden from all network indicators.
  static const _excludedDeviceTypes = ListField(StringField(), defaultTo: <String>[]);
}
