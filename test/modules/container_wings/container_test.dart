import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:tronco/tronco.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/modules/container_wings/container.dart";
import "package:waywing/util/logger.dart";

void main() {
  setUp(() {
    initializeLogger();
    mainLogger.clone();
    updateLevel(Level.debug);
  });

  // Every test uses its own monitor id so the registry builds a fresh wing with
  // the config it just parsed, instead of reusing an instance from a past test.
  var monitorCounter = 0;

  Future<ContainerWing> container(String body) async {
    final config = await reloadConfig("""
      Monitor {
        id = "CONTAINER-TEST-${monitorCounter++}"
        Wings {
          Container {
            $body
          }
        }
      }
    """);
    return config.allWings.single as ContainerWing;
  }

  test("Container is registered as a wing", () {
    expect(featherRegistry.isWing("Container"), isTrue);
  });

  test("side reserves space only on its own edge", () async {
    final wing = await container("""
      side = "right"
      width = 320
      marginRight = 16
      Clock
    """);
    final exclusiveSize = wing.exclusiveSize.value;

    expect(exclusiveSize.left, 0);
    expect(exclusiveSize.top, 0);
    expect(exclusiveSize.bottom, 0);
    expect(exclusiveSize.right, 16 + 320 + mainConfig.theme.inactiveBorderSize);
  });

  test("each side reserves its own edge", () async {
    expect(
      (await container('side = "left"\nwidth = 100\nClock')).exclusiveSize.value,
      EdgeInsets.only(left: 100 + mainConfig.theme.inactiveBorderSize),
    );
    expect(
      (await container('side = "top"\nheight = 80\nmarginTop = 8\nClock')).exclusiveSize.value,
      EdgeInsets.only(top: 88 + mainConfig.theme.inactiveBorderSize),
    );
    expect(
      (await container('side = "bottom"\nheight = 80\nClock')).exclusiveSize.value,
      EdgeInsets.only(bottom: 80 + mainConfig.theme.inactiveBorderSize),
    );
  });

  test("a container sized by its feather reserves nothing", () async {
    final wing = await container('side = "left"\nClock');

    expect(wing.exclusiveSize.value, EdgeInsets.zero);
  });

  test("appearance and input options parse", () async {
    final wing = await container("""
      showContainer = false
      takesInput = false
      opacity = 0.5
      Clock
    """);

    expect(wing.config.showContainer, isFalse);
    expect(wing.config.takesInput, isFalse);
    expect(wing.config.opacity, 0.5);
    expect(wing.config.effectiveTakesInput, isFalse);
  });

  test("a fully transparent container does not take input", () async {
    final wing = await container("opacity = 0\nClock");

    expect(wing.config.takesInput, isTrue);
    expect(wing.config.effectiveTakesInput, isFalse);
  });

  test("opacity must be between 0 and 1", () async {
    await expectLater(
      reloadConfig("Wings {\nContainer {\nopacity = 2\nClock\n}\n}"),
      throwsA(isA<UnimplementedError>()),
    );
  });

  test("exclusiveSize overrides win over the automatic value", () async {
    expect(
      (await container('side = "top"\nheight = 80\nexclusiveSizeTop = 0\nClock')).exclusiveSize.value,
      EdgeInsets.zero,
    );
    expect(
      (await container('side = "top"\nheight = 80\nexclusiveSizeTop = 20\nClock')).exclusiveSize.value,
      const EdgeInsets.only(top: 20),
    );
  });

  test("align accepts strings and numbers in Flutter coordinates", () async {
    expect(
      (await container('side = "left"\nalign = "start"\nClock')).config.alignment,
      const Alignment(-1, -1),
    );
    expect(
      (await container('side = "right"\nalign = "end"\nClock')).config.alignment,
      const Alignment(1, 1),
    );
    expect(
      (await container('side = "bottom"\nalign = -0.5\nClock')).config.alignment,
      const Alignment(-0.5, 1),
    );
    expect((await container('side = "top"\nClock')).config.alignment, const Alignment(0, -1));
  });

  test("margins on other edges do not reserve space", () async {
    final wing = await container('side = "left"\nwidth = 100\nmarginTop = 50\nmarginBottom = 20\nClock');

    expect(wing.exclusiveSize.value, EdgeInsets.only(left: 100 + mainConfig.theme.inactiveBorderSize));
  });

  test("align rejects out of range and unknown values", () async {
    // TODO: 0 these assertions depend on the config error handling TODO (see #75)
    await expectLater(
      reloadConfig("Wings {\nContainer {\nalign = 2\nClock\n}\n}"),
      throwsA(isA<UnimplementedError>()),
    );
    await expectLater(
      reloadConfig("Wings {\nContainer {\nalign = -1.5\nClock\n}\n}"),
      throwsA(isA<UnimplementedError>()),
    );
    await expectLater(
      reloadConfig('Wings {\nContainer {\nalign = "middle"\nClock\n}\n}'),
      throwsA(isA<UnimplementedError>()),
    );
  });

  test("a container without a feather does not crash", () async {
    final wing = await container("");

    expect(wing, isA<ContainerWing>());
    expect(wing.getFeathers(), isEmpty);
  });
}
