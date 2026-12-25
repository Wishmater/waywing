import "dart:io";

import "package:dbus/dbus.dart";
import "package:path/path.dart" as path;
import "package:waywing/core/service.dart";
import "package:waywing/core/service_registry.dart";
import "package:waywing/modules/app_launcher/packages/freedesktop_entry/freedesktop_entry.dart";
import "package:waywing/util/xdg_dirs.dart";

/// Resolves stable application identifiers from D-Bus connections and processes.
///
/// The StatusNotifierItem protocol only provides an app-chosen [Id], which is
/// not globally unique (Chromium/Electron apps commonly all report
/// `chrome_status_icon_1`). This service derives an application-level id from
/// the process behind a D-Bus connection instead: the desktop file id when
/// available, with process/command-line and bus-name fallbacks.
class AppIdentityService extends Service {
  AppIdentityService._();

  static void registerService(RegisterServiceCallback registerService) {
    registerService<AppIdentityService, dynamic>(
      ServiceRegistration(constructor: AppIdentityService._),
    );
  }

  DBusClient? _client;
  List<_DesktopEntryInfo>? _desktopEntriesCache;
  Set<String>? _knownDesktopIdsCache;

  DBusClient get _dbus => _client ??= DBusClient.session();

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose() async {
    await _client?.close();
    _client = null;
  }

  /// Resolves the application id owning the given D-Bus connection name.
  Future<String?> identifyDbusApp(String dbusName) async {
    try {
      final pid = await _dbus.getConnectionUnixProcessId(dbusName);
      return await identifyPid(pid, dbusName: dbusName);
    } catch (e, st) {
      logger.debug("failed to identify D-Bus app for $dbusName", error: e, stackTrace: st);
      return null;
    }
  }

  /// Resolves the application id from a process id.
  ///
  /// When [dbusName] is known, its well-known names are used for the bus-name
  /// fallback; otherwise the process's D-Bus connections are discovered from
  /// the session bus.
  Future<String?> identifyPid(int pid, {String? dbusName}) async {
    final fromCgroup = _identifyFromCgroup(pid);
    if (fromCgroup != null) return fromCgroup;

    final fromProcess = _identifyFromProcess(pid);
    if (fromProcess != null) return fromProcess;

    final fromBus = await _identifyFromBus(pid, dbusName: dbusName);
    if (fromBus != null) return fromBus;

    logger.debug("could not identify application for pid $pid");
    return null;
  }

  String? _identifyFromCgroup(int pid) {
    final contents = _readFile("/proc/$pid/cgroup");
    if (contents == null) return null;
    for (final line in contents.split("\n")) {
      final index = line.indexOf("::");
      final cgroup = index >= 0 ? line.substring(index + 2).trim() : line.trim();
      if (cgroup.isEmpty) continue;
      final unit = cgroup.split("/").last;
      final appId = _appIdFromSystemdUnit(unit);
      if (appId != null) {
        logger.debug("identified pid $pid as $appId from systemd unit $unit");
        return appId;
      }
    }
    return null;
  }

  String? _appIdFromSystemdUnit(String unit) {
    if (unit.startsWith("waywing-")) {
      final rest = unit.substring("waywing-".length);
      final separator = rest.indexOf("-");
      if (separator < 0) return null;
      var appId = rest.substring(separator + 1);
      if (appId.endsWith(".scope")) {
        appId = appId.substring(0, appId.length - ".scope".length);
      } else {
        return null;
      }
      appId = appId.replaceFirst(RegExp(r"-\d+$"), "");
      return _cleanDesktopId(appId);
    }
    if (unit.startsWith("app-flatpak-")) {
      var appId = unit.substring("app-flatpak-".length);
      if (appId.endsWith(".scope")) {
        appId = appId.substring(0, appId.length - ".scope".length);
      }
      appId = appId.replaceFirst(RegExp(r"-\d+$"), "");
      final desktopId = _cleanDesktopId(appId);
      return desktopId != null && _isKnownDesktopId(desktopId) ? desktopId : null;
    }
    if (unit.startsWith("app-")) {
      var appId = unit.substring("app-".length);
      for (final suffix in const [".service", ".scope"]) {
        if (appId.endsWith(suffix)) {
          appId = appId.substring(0, appId.length - suffix.length);
          break;
        }
      }
      final at = appId.indexOf("@");
      if (at >= 0) appId = appId.substring(0, at);
      if (appId.startsWith("gnome-")) {
        appId = appId.substring("gnome-".length);
      }
      appId = appId.replaceFirst(RegExp(r"-\d+$"), "");
      final desktopId = _cleanDesktopId(appId);
      return desktopId != null && _isKnownDesktopId(desktopId) ? desktopId : null;
    }
    return null;
  }

  String? _cleanDesktopId(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == "app") return null;
    return trimmed;
  }

  bool _isKnownDesktopId(String id) {
    _loadDesktopEntries();
    return _knownDesktopIdsCache?.contains(id) ?? false;
  }

  String? _identifyFromProcess(int pid) {
    final desktopEntries = _loadDesktopEntries();
    if (desktopEntries.isEmpty) return null;
    final executable = _readLink("/proc/$pid/exe");
    final com = _readFile("/proc/$pid/comm")?.trim();
    final cmdline = _readFile("/proc/$pid/cmdline");
    final arguments = cmdline == null ? const <String>[] : cmdline.split("\x00").where((e) => e.isNotEmpty).toList();

    final normalizedExecutables = <String>{};
    if (executable != null) normalizedExecutables.add(_normalizeExecutableName(executable));
    final rawTokens = <String>[...arguments, if (executable != null) executable];
    if (arguments.isNotEmpty) {
      normalizedExecutables.add(_normalizeExecutableName(arguments.first));
    }

    _DesktopEntryInfo? best;
    var bestScore = 0;
    for (final entry in desktopEntries) {
      var score = 0;
      for (final name in entry.executableNames) {
        if (normalizedExecutables.contains(name)) {
          score = score < 100 ? 100 : score;
        }
        for (final token in rawTokens) {
          if (!token.contains("/")) continue;
          if (token.startsWith("-") || token.contains("=")) continue;
          for (final segment in token.split("/")) {
            final lower = segment.toLowerCase();
            if (lower == name ||
                lower.startsWith("$name-") ||
                lower.startsWith("$name.") ||
                lower.startsWith("${name}_")) {
              score = score < 60 ? 60 : score;
            }
          }
        }
      }
      if (com != null &&
          com.isNotEmpty &&
          entry.startupWmClass != null &&
          com.toLowerCase() == entry.startupWmClass!.toLowerCase()) {
        score = score < 80 ? 80 : score;
      }
      if (score > bestScore || (score == bestScore && score > 0 && best != null && entry.id.compareTo(best.id) < 0)) {
        best = entry;
        bestScore = score;
      }
    }
    if (best != null) {
      logger.debug("identified pid $pid as ${best.id} from process");
      return best.id;
    }
    return null;
  }

  Future<String?> _identifyFromBus(int pid, {String? dbusName}) async {
    try {
      final allNames = await _dbus.listNames();
      final wellKnown = allNames.where((name) => name.isNotEmpty && !name.startsWith(":")).toList();
      final owned = <String>{};

      if (dbusName != null) {
        final owner = dbusName.startsWith(":") ? dbusName : await _dbus.getNameOwner(dbusName);
        if (owner == null) return null;
        await Future.wait(
          wellKnown.map((name) async {
            try {
              if (await _dbus.getNameOwner(name) == owner) owned.add(name);
            } catch (_) {}
          }),
        );
      } else {
        final connections = allNames.where((name) => name.startsWith(":")).toList();
        for (final connection in connections) {
          try {
            if (await _dbus.getConnectionUnixProcessId(connection) != pid) continue;
          } catch (_) {
            continue;
          }
          await Future.wait(
            wellKnown.map((name) async {
              try {
                if (await _dbus.getNameOwner(name) == connection) owned.add(name);
              } catch (_) {}
            }),
          );
        }
      }

      final picked = _pickBusName(owned);
      if (picked != null) logger.debug("identified pid $pid as $picked from D-Bus names");
      return picked;
    } catch (e, st) {
      logger.debug("failed to identify pid $pid from D-Bus names", error: e, stackTrace: st);
      return null;
    }
  }

  String? _pickBusName(Iterable<String> ownedNames) {
    final names = ownedNames.toSet().toList()..sort();
    if (names.isEmpty) return null;

    final entries = _desktopEntriesCache;
    if (entries != null) {
      final ids = {for (final entry in entries) entry.id.toLowerCase(): entry.id};
      for (final name in names) {
        final match = ids[name.toLowerCase()];
        if (match != null) return match;
      }
    }

    final nonStatusNotifier = names.where((name) => !name.startsWith("org.kde.StatusNotifier")).toList();
    if (nonStatusNotifier.isEmpty) return null;
    final preferred = nonStatusNotifier
        .where((name) => !name.startsWith("org.freedesktop.") && !name.startsWith("org.mpris."))
        .toList();
    return (preferred.isNotEmpty ? preferred : nonStatusNotifier).first;
  }

  List<_DesktopEntryInfo> _loadDesktopEntries() {
    final cached = _desktopEntriesCache;
    if (cached != null) return cached;
    final result = <_DesktopEntryInfo>[];
    final seen = <String>{};
    for (final dataDir in dataDirectories) {
      final directory = Directory(path.join(dataDir, "applications"));
      if (!directory.existsSync()) continue;
      List<FileSystemEntity> files;
      try {
        files = directory.listSync(recursive: true, followLinks: true);
      } catch (_) {
        continue;
      }
      for (final entity in files) {
        if (entity is! File || path.extension(entity.path) != ".desktop") continue;
        final id = getDesktopFileId(entity.path);
        if (!seen.add(id)) continue;
        try {
          final desktopEntry = DesktopEntry.parse(entity.readAsStringSync());
          final entries = desktopEntry.entries;
          if (entries[DesktopEntryKey.hidden.string]?.value.toLowerCase() == "true") continue;
          if (entries[DesktopEntryKey.noDisplay.string]?.value.toLowerCase() == "true") continue;
          final exec = entries[DesktopEntryKey.exec.string]?.value;
          final tryExec = entries[DesktopEntryKey.tryExec.string]?.value;
          final executableNames = <String>{
            if (_executableName(exec) case final execName?) execName,
            if (_executableName(tryExec) case final tryExecName?) tryExecName,
          };
          result.add(
            _DesktopEntryInfo(
              id: id,
              executableNames: executableNames,
              startupWmClass: entries[DesktopEntryKey.startupWmClass.string]?.value,
            ),
          );
        } catch (_) {}
      }
    }
    result.sort((a, b) => a.id.compareTo(b.id));
    _desktopEntriesCache = result;
    _knownDesktopIdsCache = seen;
    return result;
  }

  String? _executableName(String? command) {
    if (command == null || command.trim().isEmpty) return null;
    final match = RegExp(r'''^\s*(?:"([^"]+)"|'([^']+)'|(\S+))''').firstMatch(command);
    final executable = match?.group(1) ?? match?.group(2) ?? match?.group(3);
    if (executable == null || executable.isEmpty) return null;
    return _normalizeExecutableName(executable);
  }

  String _normalizeExecutableName(String value) {
    var name = path.basename(value).toLowerCase();
    if (name.startsWith(".")) name = name.substring(1);
    if (name.endsWith("-wrapped")) name = name.substring(0, name.length - "-wrapped".length);
    return name;
  }

  String? _readFile(String filePath) {
    try {
      return File(filePath).readAsStringSync();
    } catch (_) {
      return null;
    }
  }

  String? _readLink(String filePath) {
    try {
      return Link(filePath).targetSync();
    } catch (_) {
      return null;
    }
  }
}

class _DesktopEntryInfo {
  final String id;
  final Set<String> executableNames;
  final String? startupWmClass;

  _DesktopEntryInfo({
    required this.id,
    required this.executableNames,
    required this.startupWmClass,
  });
}
