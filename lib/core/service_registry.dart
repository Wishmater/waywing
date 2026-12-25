import "package:config/config.dart";
import "package:dartx/dartx.dart";
import "package:miga/miga.dart";
import "package:path/path.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather.dart";
import "package:waywing/core/server.dart";
import "package:waywing/core/service.dart";
import "package:waywing/modules/app_launcher/service/application_service.dart";
import "package:waywing/modules/aria2/aria2_service.dart";
import "package:waywing/modules/battery/battery_service.dart";
import "package:waywing/modules/bitwarden/bitwarden_service.dart";
import "package:waywing/modules/clock/time_service.dart";
import "package:waywing/modules/command_palette/user_command_service.dart";
import "package:waywing/services/compositors/compositor.dart";
import "package:waywing/modules/nm/service/nm_service.dart";
import "package:waywing/modules/notification/notification_service.dart";
import "package:waywing/modules/session/os_info_service.dart";
import "package:waywing/modules/session/session_service.dart";
import "package:waywing/modules/system_tray/service/system_tray_service.dart";
import "package:waywing/modules/volume/volume_service.dart";
import "package:waywing/services/app_identity/app_identity_service.dart";
import "package:waywing/services/network_icon/network_icon_service.dart";
import "package:waywing/util/logger.dart";

final serviceRegistry = ServiceRegistry._();
final _logger = mainLogger.clone(properties: [LogType("ServiceRegistry")]);

typedef ServiceConstructor<T extends Service> = T Function();

class ServiceRegistration<T extends Service<Conf>, Conf> {
  final ServiceConstructor<T> constructor;
  final SchemaBuilder? schemaBuilder;
  final ConfigBuilder? configBuilder;

  ServiceRegistration({
    required this.constructor,
    this.schemaBuilder,
    this.configBuilder,
  }) : assert(schemaBuilder == null && configBuilder == null || schemaBuilder != null && configBuilder != null);
}

// TODO: 3 SCOPING only Feather and Service should be able to implement this (see #135)
abstract class ServiceConsumer {
  // the only requirement is proper equals and hashCode implementation, but we can't enforce that
}

/// FeatherRegistry keeps track of all feather types and can map name strings to instances
/// this also makes sure that only one instance of each Feather is constructed,
/// and that it is de-referenced when disposing it
class ServiceRegistry {
  ServiceRegistry._() {
    _registerDefaultServices();
  }

  final Map<Type, ServiceRegistration> _registeredServices = {};
  final Map<Type, List<ServiceConsumer>> _requestedServices = {};
  final Map<Type, Future<Service>> _initializedServices = {};

  void registerService<T extends Service<Conf>, Conf>(ServiceRegistration<T, Conf> registration) {
    final serviceType = T;
    assert(
      !_registeredServices.containsKey(serviceType),
      "Trying to register a Feather that already exists: $serviceType",
    );
    _registeredServices[serviceType] = registration;
  }

  /// Feathers usually want to call this in their init method, await it,
  /// and keep the instance to then use in their widgets.
  /// Feather widgets aren't built until the feather init() is done, so if the
  /// feather init() awaits services requests, it will then be safe to use the
  /// returned instances in the build methods.
  Future<T> requestService<T extends Service>(ServiceConsumer consumer) {
    _logger.debug("Initializing service: $T");
    final serviceType = T;
    final existingService = _initializedServices[serviceType];
    if (existingService != null) {
      assert(
        _requestedServices.containsKey(serviceType),
        "$serviceType is initialized, but wasn't requested, this shouldn't be possible",
      );
      _requestedServices[serviceType]!.add(consumer);
      return existingService as Future<T>;
    } else {
      assert(
        !_requestedServices.containsKey(serviceType),
        "$serviceType isn't initialized, but was already requested, this shouldn't be possible",
      );
      _requestedServices[serviceType] = [consumer];
      assert(
        _registeredServices.containsKey(serviceType),
        "Trying to request a Service that isn't registered: $serviceType",
      );
      final initFuture = _initializeService<T>();
      _initializedServices[serviceType] = initFuture;
      return initFuture;
    }
  }

  Future<T> _initializeService<T extends Service>() async {
    final serviceType = T;
    final registration = _registeredServices[serviceType]!;
    final service = registration.constructor() as T;
    if (registration.configBuilder != null) {
      service.config =
          mainConfig.dynamicSchemas.firstOrNullWhere((e) => e.$1 == "$serviceType")?.$2 ??
          registration.configBuilder!(BlockData.empty());
    }
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    service.logger = mainLogger.clone(properties: [LogType("$serviceType")]);
    try {
      await service.init();
    } catch (e, st) {
      var error = e;
      if (e is FormatException) {
        error = MigaDiagnostic.formatExcpetion("Format exception", e);
      }
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      service.logger.error(
        "Error thrown while initializing service $serviceType",
        error: error,
        stackTrace: st,
      );
      service.hasInitializationError = true;

      // TODO: 2 show error notification, and remove it when the service is disposed (see #42)

      // we want this error to bubble up, so that feather initializations that depend on this service also fail
      throw ServiceInitializationError(service);
      // rethrow; // better th throw a different error instead of rethrowing, so the same stacktrace isn't logged twice
    }
    if (service.actions case final actions?) {
      // TODO: 0 router declarations don't react to config reload (modal) (see #40)
      for (final entry in actions.entries) {
        WaywingServer.instance.router.register(
          join("$serviceType", entry.key),
          entry.value,
        );
      }
    }
    service.isInitialized = true;
    return service;
  }

  /// Feathers don't need to call this on dispose(), because disposed feathers
  /// are autommatically released of all requested services. The methot only exists
  /// for feathers that want to request/release services for a portion of the feather's
  /// lifetime, which should be rare.
  Future<void> releaseService(ServiceConsumer consumer, Type serviceType) async {
    assert(
      _requestedServices.containsKey(serviceType),
      "Trying to release a service that hasn't been requested by any consumer: $serviceType $consumer",
    );
    assert(
      _requestedServices[serviceType]!.contains(consumer),
      "Trying to release a service that hasn't been requested by this consumer: $serviceType $consumer",
    );
    return _releaseService(consumer, serviceType);
  }

  Future<void> _releaseService(ServiceConsumer consumer, Type serviceType) async {
    final dependentConsumers = _requestedServices[serviceType]!;
    final removed = dependentConsumers.remove(consumer);
    if (removed && dependentConsumers.isEmpty) {
      _requestedServices.remove(serviceType);
      _disposeService(serviceType);
    }
  }

  Future<void> _disposeService(Type serviceType) async {
    assert(
      _initializedServices.containsKey(serviceType),
      "Trying to dereference a Service that hasn't been initialized: $serviceType",
    );
    final service = await _initializedServices.remove(serviceType)!;
    if (service.actions case final actions?) {
      for (final entry in actions.entries) {
        WaywingServer.instance.router.unregister(join("$serviceType", entry.key));
      }
    }
    await service.dispose();
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    await service.logger.destroy();
    await _onConsumerDereferenced(service);
  }

  // TODO: 3 SCOPING only FeatherRegistry should be able to access this (see #136)
  Future<void> onFeatherDereferenced(Feather feather) async {
    return _onConsumerDereferenced(feather);
  }

  Future<void> _onConsumerDereferenced(ServiceConsumer consumer) async {
    final toRelease = <Type>[];
    for (final service in _requestedServices.keys) {
      toRelease.add(service);
    }
    final futures = <Future<void>>[];
    for (final service in toRelease) {
      futures.add(_releaseService(consumer, service));
    }
    await Future.wait(futures);
  }

  Map<String, ({BlockSchema schema, dynamic Function(BlockData) from})> getSchemaTables() => {
    for (final e in _registeredServices.entries)
      if (e.value.schemaBuilder != null)
        e.key.toString(): (schema: e.value.schemaBuilder!(), from: e.value.configBuilder!),
  };

  // TODO: 3 SCOPING only ConfigWatcher should be able to call this (see #137)
  void onConfigUpdated() {
    for (final e in _initializedServices.entries) {
      final registration = _registeredServices[e.key]!;
      if (registration.configBuilder == null) continue;
      e.value.then((service) {
        final oldConfig = service.config;
        final newConfig =
            mainConfig.dynamicSchemas.firstOrNullWhere((v) => v.$1 == e.key.toString())?.$2 ??
            registration.configBuilder!(BlockData.empty());
        service.config = newConfig;
        service.onConfigUpdated(oldConfig);
      });
    }
  }

  void _registerDefaultServices() {
    TimeService.registerService(registerService);
    AppIdentityService.registerService(registerService);
    SystemTrayService.registerService(registerService);
    NetworkManagerService.registerService(registerService);
    BatteryService.registerService(registerService);
    VolumeService.registerService(registerService);
    SessionService.registerService(registerService);
    OsInfoService.registerService(registerService);
    NotificationsService.registerService(registerService);
    ApplicationService.registerService(registerService);
    CompositorService.registerService(registerService);
    UserCommandService.registerService(registerService);
    Aria2Service.registerService(registerService);
    NetworkIconService.registerService(registerService);
    BitwardenService.registerService(registerService);
  }
}

typedef RegisterServiceCallback =
    void Function<T extends Service<Conf>, Conf>(ServiceRegistration<T, Conf> constructor);

class ServiceInitializationError<T> extends Error {
  final Service<T> service;

  ServiceInitializationError(this.service);

  @override
  String toString() => "Error while initializing service ${service.runtimeType}";
}
