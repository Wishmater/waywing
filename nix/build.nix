{
  pkgs ? import <nixpkgs> { },
}:

let
  common = import ./common.nix { inherit pkgs; };
  inherit (common)
    pubspecLock
    gitHashes
    flutter
    engines
    waylandDeps
    nucleoRust
    ;

  waywingctl = import ./waywingctl.nix {
    inherit pkgs;
    version = "0.0.20";
  };

  runtimeLibraryPath = pkgs.lib.makeLibraryPath [ pkgs.pulseaudio pkgs.vulkan-loader ];
in
flutter.buildFlutterApplication {
  pname = "waywing";
  version = "0.0.20";

  src = ./..;

  inherit pubspecLock gitHashes;

  nativeBuildInputs = with pkgs; [
    autoPatchelfHook
    makeWrapper
    zigPackages."0.17"

    # required by the GTK plugins and by the GStreamer-backed audio plugin
    gtk-layer-shell
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-libav
    libunwind
    elfutils
    orc
  ];

  buildInputs = with pkgs; [
    wayland
    libxkbcommon
    vulkan-loader
    pulseaudio
  ];

  # Keep the exported waywing_* and filo_window_* symbols.
  dontStrip = true;
  # Flutter/filo dlopen native libraries from the bundle's lib directory.
  autoPatchelfFlags = [ "--preserve-origin" ];

  preBuild = ''
    export NIX_NUCLEO_PRECOMPILED_SO_PATH=${nucleoRust}/lib/libnucleo_dart.so
    export FILO_ENGINE_LIB_RELEASE=${engines.release}/lib/libflutter_engine.so
    export FILO_ICU_DATA=${engines.common}/icudtl.dat
    export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/zig-global-cache"
    mkdir -p "$ZIG_GLOBAL_CACHE_DIR"

    rm -rf wayland/zig-pkg
    mkdir -p wayland/zig-pkg
    cp -r ${waylandDeps}/* wayland/zig-pkg/

    # Zig uses both the project-local zig-pkg directory and the global
    # package cache, depending on how the dependency graph is loaded.
    mkdir -p "$ZIG_GLOBAL_CACHE_DIR/p"
    cp -r ${waylandDeps}/* "$ZIG_GLOBAL_CACHE_DIR/p/"
  '';

  buildPhase = ''
    runHook preBuild

    dart wayland/tool/wayland.dart build-release --optimize fast

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/app" "$debug"
    cp -r build/wayland/x64/release/bundle "$out/app/waywing"

    install -Dm755 ${waywingctl}/bin/waywingctl "$out/bin/waywingctl"
    install -Dm644 wayland/waywing.desktop "$out/share/applications/waywing.desktop"

    runHook postInstall
  '';

  postInstall = ''
    # The real host must stay in the bundle: it resolves the engine, ICU data
    # and assets relative to its own directory.
    cat >"$out/bin/waywing" <<'EOF'
#!@shell@
export LD_LIBRARY_PATH="@runtimeLibraryPath@''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "@out@/app/waywing/waywing" "$@"
EOF
    substituteInPlace "$out/bin/waywing" \
      --replace-fail "@shell@" "${pkgs.runtimeShell}" \
      --replace-fail "@runtimeLibraryPath@" "${runtimeLibraryPath}" \
      --replace-fail "@out@" "$out"
    chmod +x "$out/bin/waywing"
  '';

  meta = {
    description = "A Wayland desktop shell made with Flutter";
    homepage = "https://github.com/Wishmater/waywing";
    mainProgram = "waywing";
    platforms = [ "x86_64-linux" ];
  };
}
