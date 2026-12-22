{
  pkgs ? import <nixpkgs> { },
}:

let
  lib = pkgs.lib;
  version = "3.50.3";
  engineRevision = "95122026668d749d712dbdb069255e7385e5029f";

  releaseUrl = "https://github.com/ross96D/flutter-ci/releases/download/engine%2F${engineRevision}";

  fetchAsset =
    name: hash:
    pkgs.fetchurl {
      url = "${releaseUrl}/${name}";
      inherit hash;
    };

  engineDebugAsset = fetchAsset "engine.debug.tar.xz" "sha256-Ec/+4jyVGrju6lHYiOdsRPPL61KgvOVkIE4NGSew8L8=";
  engineReleaseAsset = fetchAsset "engine.release-small.tar.xz" "sha256-lKgBZmUH5YaPMCfbb8mqEAu3ERR4vCkbzhG3iqodhGU=";
  commonAsset = fetchAsset "common.tar.xz" "sha256-qR4EbL7Fk4rkDYgFnayqs6CcTA0TAoknMh53MQZIXW0=";

  runtimeLibraryPath = lib.makeLibraryPath [
    pkgs.stdenv.cc.cc.lib
    pkgs.fontconfig
    pkgs.freetype
    pkgs.expat
  ];

  mkEngine =
    name: src:
    pkgs.runCommand "filo-${name}-${version}"
      {
        nativeBuildInputs = [
          pkgs.patchelf
          pkgs.xz
        ];
        strictDeps = true;
      }
      ''
        mkdir -p "$out/lib"
        tar -xJf ${src} -C "$out/lib"

        patchelf \
          --set-rpath '$ORIGIN:${runtimeLibraryPath}' \
          "$out/lib/libflutter_engine.so"
      '';

  common = pkgs.runCommand "filo-engine-common-${version}"
    {
      nativeBuildInputs = [
        pkgs.patchelf
        pkgs.xz
      ];
      strictDeps = true;
    }
    ''
      mkdir -p "$out"
      tar -xJf ${commonAsset} -C "$out"

      patchelf \
        --set-interpreter ${pkgs.stdenv.cc.bintools.dynamicLinker} \
        --set-rpath '${runtimeLibraryPath}' \
        "$out/gen_snapshot"
    '';

in
{
  debug = mkEngine "engine-debug" engineDebugAsset;
  release = mkEngine "engine-release" engineReleaseAsset;
  inherit common;
}
