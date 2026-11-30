{
  pkgs ? import <nixpkgs> { },
}:

let
  build = import ./build.nix { inherit pkgs; };
  pubspecLock = pkgs.lib.importJSON ./../pubspec.lock.json;
  gitHashes = pkgs.lib.importJSON ./../pubspecGitHashes.json;
  nucleoDartSrc = pkgs.fetchFromGitHub {
    owner = "ross96D";
    repo = "nucleo.dart";
    rev = pubspecLock.packages.nucleo_dart.description."resolved-ref";
    sha256 = gitHashes.nucleo_dart;
  };
  nucleoRust = import "${nucleoDartSrc}/nix/build.nix" { inherit pkgs; };

in
pkgs.mkShell {

  # Inherits all buildInputs/nativeBuildInputs from build.nix
  inputsFrom = [ build ];

  # Add other packages needed for dev, but not for build
  buildInputs = with pkgs; [

    jq
    yq

    flutter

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
    xorg.libXdmcp
    lerc
    libxkbcommon
    libepoxy
    xorg.libXtst

    # required by gtk-layer-shell
    ninja

    # required by pulseaudio
    pulseaudio

  ];

  shellHook = ''
    export LD_LIBRARY_PATH=build/linux/x64/debug/bundle/lib:${pkgs.pulseaudio.out}/lib
    export NIX_NUCLEO_PRECOMPILED_SO_PATH=${nucleoRust}/lib/libnucleo_dart.so
  '';

}
