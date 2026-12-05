import "package:config/config.dart";
import "package:config_gen/config_gen.dart";

part "launcher_config.config.dart";

/// Application launcher.
@Config(documentationName: "AppLauncher")
mixin LauncherConfigBase {
  /// Terminal executable used for applications that request to run in a terminal.
  static const _terminalCommand = StringField(nullable: true);

  /// Application icon size. Defaults to the current XDG icon theme size.
  static const _iconSize = IntegerNumberField(nullable: true);
}
