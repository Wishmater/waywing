{
  pkgs ? import <nixpkgs> { },
}:

let
  pubspecLock = pkgs.lib.importJSON ./../pubspec.lock.json;
  gitHashes = pkgs.lib.importJSON ./../pubspecGitHashes.json;

  flutter = import ./flutter.nix { inherit pkgs; };
  engines = import ./engine.nix { inherit pkgs; };
  waylandDeps = import ./wayland-deps.nix { inherit pkgs; };

  nucleoDartSrc = pkgs.fetchFromGitHub {
    owner = "ross96D";
    repo = "nucleo.dart";
    rev = pubspecLock.packages.nucleo_dart.description."resolved-ref";
    sha256 = gitHashes.nucleo_dart;
  };

  nucleoRust = import "${nucleoDartSrc}/nix/build.nix" { inherit pkgs; };
in
{
  inherit
    pubspecLock
    gitHashes
    flutter
    engines
    waylandDeps
    nucleoRust
    ;
}
