{
  pkgs ? import <nixpkgs> { },
}:

let
  common = import ./common.nix { inherit pkgs; };
  inherit (common)
    pubspecLock
    gitHashes
    flutter
    nucleoRust
    ;

  waywingctl = import ./waywingctl.nix {
    inherit pkgs;
    version = "0.0.20";
  };
in
flutter.buildFlutterApplication {
  pname = "waywing-gtk";
  version = "0.0.20";

  src = ./..;

  inherit pubspecLock gitHashes;

  # Build the GTK runner with the same source tree. This is compile-only:
  # lib/main.dart installs the filo windowing owner, so the resulting bundle
  # will not run under the GTK runner.
  preBuild = ''
    export NIX_NUCLEO_PRECOMPILED_SO_PATH=${nucleoRust}/lib/libnucleo_dart.so
  '';

  # The nixpkgs default expands $flutterBuildFlags as a scalar, which drops all
  # but the first flag when the list is turned into a bash array.
  buildPhase = ''
    runHook preBuild

    mkdir -p build/flutter_assets/fonts
    flutter build linux -v --split-debug-info="$debug" --release --no-tree-shake-icons

    runHook postBuild
  '';

  nativeBuildInputs = with pkgs; [
    gtk-layer-shell
    libunwind
    elfutils
  ];

  buildInputs = with pkgs; [
    gtk-layer-shell
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-libav
    orc
  ];

  postInstall = ''
    install -Dm755 ${waywingctl}/bin/waywingctl "$out/bin/waywingctl"
    install -Dm644 wayland/waywing.desktop "$out/share/applications/waywing.desktop"
  '';

  meta = {
    description = "Waywing GTK runner build (compile-only; the app runtime uses filo)";
    homepage = "https://github.com/Wishmater/waywing";
    mainProgram = "waywing";
    platforms = [ "x86_64-linux" ];
  };
}
