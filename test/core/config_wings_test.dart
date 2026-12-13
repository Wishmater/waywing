import "package:filo_windowing/filo_windowing.dart";
import "package:flutter/painting.dart";
import "package:flutter_test/flutter_test.dart";
import "package:tronco/tronco.dart";
import "package:waywing/core/config.dart";
import "package:waywing/core/feather_registry.dart";
import "package:waywing/modules/bar/bar_wing.dart";
import "package:waywing/modules/image/image_wing.dart";
import "package:waywing/util/logger.dart";

void main() {
  setUp(() {
    initializeLogger();
    mainLogger.clone();
    updateLevel(Level.debug);
  });

  test("non-wing feather in Wings is skipped", () async {
    final config = await reloadConfig("Wings { SystemTray }");

    expect(config.allWings, isEmpty);
  });

  test("registry reports which feathers are wings", () {
    expect(featherRegistry.isWing("Bar"), isTrue);
    expect(featherRegistry.isWing("Image"), isTrue);
    expect(featherRegistry.isWing("SystemTray"), isFalse);
    expect(featherRegistry.isWing("NotRegistered"), isFalse);
  });

  test("valid wings still load when a non-wing feather is present", () async {
    final config = await reloadConfig("Wings { Bar {} SystemTray }");

    expect(config.allWings.map((e) => e.name), ["Bar"]);
  });

  test("root Wings use defaultMonitor and the top layer", () async {
    final config = await reloadConfig('defaultMonitor = "DP-2"\nWings { Bar {} }');

    expect(config.monitors, hasLength(1));
    final monitor = config.monitors.single;
    expect(monitor.id, "DP-2");
    expect(monitor.layers, hasLength(1));
    expect(monitor.layers.single.layer, FiloLayer.top);
    expect(monitor.layers.single.wings.map((e) => e.name), ["Bar"]);
  });

  test("monitor without id targets the compositor default output", () async {
    final config = await reloadConfig("Monitor { Wings { Bar {} } }");

    expect(config.monitors, hasLength(1));
    expect(config.monitors.single.id, isNull);
  });

  test("root Wings merge with a monitor that has no id", () async {
    final config = await reloadConfig("""
      Wings { Bar {} }
      Monitor {
        Wings { Notifications }
      }
    """);

    expect(config.monitors, hasLength(1));
    expect(config.monitors.single.id, isNull);
    expect(config.monitors.single.wings.map((e) => e.name), ["Bar", "Notifications"]);
  });

  test("only the default monitor omits the wing id prefix", () async {
    final config = await reloadConfig("""
      Monitor { Wings { Bar {} } }
      Monitor {
        id = "DP-1"
        Wings { Bar {} }
      }
    """);

    expect(config.allWings.map((e) => e.uniqueId), ["Bar[0]", "monitor@DP-1.Bar[0]"]);
  });

  test("wing ids spell out monitor and layer", () async {
    final config = await reloadConfig("""
      defaultMonitor = "DP-1"
      Layer {
        layer = "overlay"
        Wings { Notifications }
      }
      Monitor {
        id = "DP-2"
        Layer {
          layer = "overlay"
          Wings { Notifications }
        }
      }
    """);

    expect(config.allWings.map((e) => e.uniqueId), [
      "layer@overlay.Notifications[0]",
      "monitor@DP-2.layer@overlay.Notifications[0]",
    ]);
  });

  test("monitors and nested layers are normalized", () async {
    final config = await reloadConfig("""
      Monitor {
        id = "DP-1"
        Wings { Bar {} }
        Layer {
          layer = "overlay"
          requestKeyboardFocus = true
          Wings { Notifications }
        }
      }
    """);

    expect(config.monitors, hasLength(1));
    final monitor = config.monitors.single;
    expect(monitor.id, "DP-1");
    expect(monitor.layers.map((e) => e.layer), [FiloLayer.top, FiloLayer.overlay]);
    expect(monitor.layers.map((e) => e.requestKeyboardFocus), [false, true]);
    expect(monitor.wings.map((e) => e.name), ["Bar", "Notifications"]);
  });

  test("root Layer applies to defaultMonitor", () async {
    final config = await reloadConfig("""
      defaultMonitor = "DP-3"
      Layer {
        layer = "background"
        Wings { Notifications }
      }
    """);

    expect(config.monitors, hasLength(1));
    expect(config.monitors.single.id, "DP-3");
    expect(config.monitors.single.layers.single.layer, FiloLayer.background);
  });

  test("wings on different monitors get different ids", () async {
    final config = await reloadConfig("""
      Monitor {
        id = "DP-1"
        Wings { Bar {} }
      }
      Monitor {
        id = "DP-2"
        Wings { Bar {} }
      }
    """);

    final wings = config.allWings;
    expect(wings, hasLength(2));
    expect(wings[0].uniqueId, isNot(wings[1].uniqueId));
    expect(wings.map((e) => e.monitor), ["DP-1", "DP-2"]);
  });

  test("implicit and explicit default monitor groups merge", () async {
    final config = await reloadConfig("""
      defaultMonitor = "DP-1"
      Wings { Bar {} }
      Monitor {
        id = "DP-1"
        Wings { Notifications }
      }
    """);

    expect(config.monitors, hasLength(1));
    expect(config.monitors.single.id, "DP-1");
    expect(config.monitors.single.layers, hasLength(1));
    expect(config.monitors.single.wings.map((e) => e.name), ["Bar", "Notifications"]);
  });

  test("repeated layers on the same monitor merge", () async {
    final config = await reloadConfig("""
      Monitor {
        id = "DP-1"
        Layer {
          layer = "overlay"
          Wings { Notifications }
        }
        Layer {
          layer = "overlay"
          Wings { Notifications }
        }
      }
    """);

    expect(config.monitors.single.layers, hasLength(1));
    expect(config.monitors.single.layers.single.wings, hasLength(2));
  });

  test("Image can be used as a background wing", () async {
    final config = await reloadConfig("""
      Layer {
        layer = "background"
        Wings { Image { path = "/tmp/wallpaper.png" } }
      }
    """);

    final layer = config.monitors.single.layers.single;
    expect(layer.layer, FiloLayer.background);
    expect(layer.wings.single, isA<ImageWing>());
  });

  test("Image can be nested inside a feather container", () async {
    final config = await reloadConfig("""
      Monitor {
        id = "IMAGE-TEST"
        Wings {
          Bar {
            Start { Image { path = "/tmp/wallpaper.png" } }
          }
        }
      }
    """);

    final bar = config.allWings.single as BarWing;
    final image = bar.startFeathers.single;
    expect(image, isA<ImageWing>());
    expect(image.components.value.single.buildIndicators, isNotNull);
    expect(image.components.value.single.buildPopover, isNotNull);
  });

  test("Image visual options default to a plain image", () async {
    final config = await reloadConfig("""
      Monitor {
        id = "IMAGE-DEFAULTS"
        Wings { Image { path = "/tmp/wallpaper.png" } }
      }
    """);

    final image = config.allWings.single as ImageWing;
    expect(image.config.opacity, 1);
    expect(image.config.dim, 0);
    expect(image.config.blur, 0);
    expect(image.config.unfocusedOpacity, isNull);
    expect(image.config.unfocusedDim, isNull);
    expect(image.config.unfocusedBlur, isNull);
  });

  test("Image visual options and unfocused overrides parse", () async {
    final config = await reloadConfig("""
      Monitor {
        id = "IMAGE-VISUALS"
        Wings {
          Image {
            path = "/tmp/wallpaper.png"
            opacity = 0.8
            dim = 0.25
            blur = 12
            unfocusedOpacity = 0.4
            unfocusedDim = 0.6
            unfocusedBlur = 24
          }
        }
      }
    """);

    final image = config.allWings.single as ImageWing;
    expect(image.config.opacity, 0.8);
    expect(image.config.dim, 0.25);
    expect(image.config.blur, 12);
    expect(image.config.unfocusedOpacity, 0.4);
    expect(image.config.unfocusedDim, 0.6);
    expect(image.config.unfocusedBlur, 24);
  });

  test("Defaults accept partial Image options without a path", () async {
    final config = await reloadConfig("""
      Defaults {
        Image { fit = "contain" }
      }
    """);

    expect(config.featherDefaults, isNotNull);
  });

  test("Defaults apply to Image and explicit options win", () async {
    final config = await reloadConfig("""
      Defaults {
        Image {
          fit = "contain"
          opacity = 0.25
        }
      }
      Monitor {
        id = "IMAGE-PARTIAL-DEFAULTS"
        Wings {
          Image {
            path = "/tmp/wallpaper.png"
            opacity = 0.8
          }
        }
      }
    """);

    final image = config.allWings.single as ImageWing;
    expect(image.config.path, "/tmp/wallpaper.png");
    expect(image.config.fit, BoxFit.contain);
    expect(image.config.opacity, 0.8);
  });

  test("Image path is still required in Wings", () async {
    await expectLater(
      reloadConfig("Wings { Image }"),
      throwsA(isA<UnimplementedError>()),
    );
  });

  test("Defaults still reject invalid values", () async {
    await expectLater(
      reloadConfig("Defaults { Image { opacity = 2 } }"),
      throwsA(isA<UnimplementedError>()),
    );
  });
}
