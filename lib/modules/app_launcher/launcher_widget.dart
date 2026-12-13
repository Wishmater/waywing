import "dart:io";

import "package:flutter/material.dart";
import "package:fz_icons/fz_icons.dart";
import "package:waywing/modules/app_launcher/service/application_service.dart";
import "package:waywing/modules/app_launcher/service/application.dart";
import "package:waywing/modules/app_launcher/launcher_config.dart";
import "package:waywing/util/logger.dart";
import "package:waywing/widgets/searchopts/searchopts.dart";

final _logger = mainLogger.clone(properties: [const LogType("AppLauncher")]);

/// Icon paths that already produced a warning, so image rebuilds don't log again.
final _warnedIcons = <String>{};

class LauncherWidget extends StatelessWidget {
  final List<Application> applications;
  final ApplicationService service;
  final LauncherConfig config;
  final void Function() close;

  const LauncherWidget({
    super.key,
    required this.service,
    required this.applications,
    required this.config,
    required this.close,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SearchOptions(
          options: Option.from(applications, ApplicationOption.from),
          renderOption: _renderOption,
          onSelected: _run,
          height: constraints.maxHeight.toDouble(),
        );
      },
    );
  }

  Widget _renderOption(BuildContext context, Application app, SearchOptionsRenderConfig searchoptConfig) {
    return ListTileOptionWidget(
      app: app,
      optsConfig: searchoptConfig,
      onTap: () => _run(app),
      config: config,
    );
  }

  void _run(Application app) async {
    try {
      await service.run(app, config.terminalCommand);
    } finally {
      close();
    }
  }
}

class ApplicationOption extends Option<Application> {
  final Application app;
  const ApplicationOption(this.app);

  @override
  Application get object => app;

  @override
  int get identifier => app.hashCode;

  @override
  StringOptionValue get primaryValue => StringOptionValue(app.name);

  @override
  StringOptionValue get secondaryValue => StringOptionValue(app.comment ?? "");

  factory ApplicationOption.from(Application app) {
    return ApplicationOption(app);
  }
}

class ListTileOptionWidget extends StatelessWidget {
  final Application app;
  final SearchOptionsRenderConfig optsConfig;
  final VoidCallback onTap;
  final LauncherConfig config;

  const ListTileOptionWidget({
    required this.app,
    required this.optsConfig,
    required this.onTap,
    required this.config,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconSize = config.iconSize ?? XdgIconTheme.of(context)?.size;
    return ListTile(
      leading: app.icon != null ? _RenderIcon(icon: app.icon!, iconSize: iconSize) : SizedBox(width: 35),
      title: Text(
        app.name,
        style: theme.textTheme.bodyLarge,
        softWrap: false,
        overflow: TextOverflow.fade,
      ),
      onTap: onTap,
      subtitle: app.comment != null
          ? Text(
              app.comment!,
              softWrap: false,
              overflow: TextOverflow.fade,
              style: theme.textTheme.bodySmall,
            )
          : SizedBox.shrink(),
      enabled: true,
      tileColor: Colors.transparent,
    );
  }
}

class _RenderIcon extends StatelessWidget {
  final String icon;
  final int? iconSize;
  const _RenderIcon({required this.icon, required this.iconSize});

  @override
  Widget build(BuildContext context) {
    // TODO: 2 migrate to FzIcon (see #50)
    final size = iconSize?.toDouble() ?? TextIcon.getIconEffectiveSize(context);
    final Widget iconWidget;
    if (icon.startsWith("/")) {
      iconWidget = Image.file(
        File(icon),
        errorBuilder: (context, error, stackTrace) {
          if (_warnedIcons.add(icon)) {
            _logger.warning("could not load icon $icon", error: error, stackTrace: stackTrace);
          }
          return SizedBox.shrink();
        },
      );
    } else {
      iconWidget = XdgIcon(
        name: icon,
        size: size.round(),
        iconNotFoundBuilder: () => SizedBox.shrink(),
        errorBuilder: (context, error, stackTrace) {
          if (_warnedIcons.add(icon)) {
            _logger.warning("could not load icon $icon", error: error, stackTrace: stackTrace);
          }
          return SizedBox.shrink();
        },
      );
    }
    // the icon always gets a fixed size so a failing icon can't take over the
    // whole ListTile (see https://github.com/Wishmater/waywing/issues/182)
    return SizedBox.square(dimension: size, child: iconWidget);
  }
}
