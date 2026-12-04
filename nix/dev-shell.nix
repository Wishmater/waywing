{
  pkgs ? import <nixpkgs> { },
}:

let
  common = import ./common.nix { inherit pkgs; };
  inherit (common)
    flutter
    engines
    waylandDeps
    nucleoRust
    ;

  build = import ./build.nix { inherit pkgs; };

  waywingctl = import ./waywingctl.nix {
    inherit pkgs;
    version = "0.0.20";
  };

  runtimeLibraryPath = pkgs.lib.makeLibraryPath [
    pkgs.pulseaudio
    pkgs.vulkan-loader
    pkgs.wayland
    pkgs.libxkbcommon
  ];
in
pkgs.mkShell {
  # Inherits all buildInputs/nativeBuildInputs from build.nix.
  inputsFrom = [ build ];

  buildInputs = with pkgs; [
    jq
    yq
    go-task

    flutter.wrapped
    waywingctl

    cmake
    clang

    pkg-config
    gtk3
    libsysprof-capture
    pcre2
    util-linux
    libselinux
    libsepol
    libthai
    libdatrie
    libxdmcp
    lerc
    libepoxy
    libxtst

    # required by gtk-layer-shell
    ninja
  ];

  shellHook = ''
    if [ ! -d wayland/zig-pkg ] || [ -z "$(ls -A wayland/zig-pkg 2>/dev/null)" ]; then
      rm -rf wayland/zig-pkg
      mkdir -p wayland/zig-pkg
      cp -r ${waylandDeps}/* wayland/zig-pkg/
    fi

    export LD_LIBRARY_PATH="build/wayland/x64/debug/bundle/lib:${runtimeLibraryPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    # The store .so is read-only (0555), and the nucleo hook copies its mode
    # into .dart_tool. Use a writable copy so repeated builds can overwrite it.
    mkdir -p .nucleo
    install -m 644 ${nucleoRust}/lib/libnucleo_dart.so .nucleo/libnucleo_dart.so
    export NIX_NUCLEO_PRECOMPILED_SO_PATH="$PWD/.nucleo/libnucleo_dart.so"
    chmod -R u+w .dart_tool/hooks_runner/shared/nucleo_dart 2>/dev/null || true

    export FILO_ENGINE_LIB=${engines.debug}/lib/libflutter_engine.so
    export FILO_ENGINE_LIB_RELEASE=${engines.release}/lib/libflutter_engine.so
    export FILO_ICU_DATA=${engines.common}/icudtl.dat
  '';
}
