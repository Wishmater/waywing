import "package:flutter_test/flutter_test.dart";
import "package:tronco/tronco.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/util/logger.dart";

void main() {
  setUp(() {
    initializeLogger();
    mainLogger.clone();
    updateLevel(Level.debug);
  });

  test("non-wing feather in Wings is skipped", () async {
    final config = await reloadConfig("Wings { SystemTray }");

    expect(config.wings, isEmpty);
  });

  test("registry reports which feathers are wings", () {
    expect(featherRegistry.isWing("Bar"), isTrue);
    expect(featherRegistry.isWing("SystemTray"), isFalse);
    expect(featherRegistry.isWing("NotRegistered"), isFalse);
  });

  test("valid wings still load when a non-wing feather is present", () async {
    final config = await reloadConfig("Wings { Bar {} SystemTray }");

    expect(config.wings.map((e) => e.name), ["Bar"]);
  });
}
