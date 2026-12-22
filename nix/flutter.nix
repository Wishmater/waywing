{
  pkgs ? import <nixpkgs> { },
}:

let
  data = pkgs.lib.importJSON ./flutter-3.50.3.json;

  # Reuse the 3.50 patch set that nixpkgs carries. It applies to 3.50.3.
  patches = pkgs.flutterPackages.v3_50.unwrapped.patches;

  unwrapped = pkgs.flutterPackages.mkFlutter (
    data
    // {
      inherit patches;
    }
  );

  wrapped = pkgs.callPackage "${pkgs.path}/pkgs/development/compilers/flutter/wrapper.nix" {
    flutter = unwrapped;
    supportedTargetFlutterPlatforms = [
      "linux"
      "universal"
    ];
    artifactHashes = data.artifactHashes;
  };

  buildFlutterApplication = pkgs.callPackage "${pkgs.path}/pkgs/development/compilers/flutter/build-support/build-flutter-application.nix" {
    flutter = wrapped;
  };

in
{
  inherit
    unwrapped
    wrapped
    buildFlutterApplication
    ;
}
