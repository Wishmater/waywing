{
  pkgs ? import <nixpkgs> { },
}:

let
  lib = pkgs.lib;
  version = "3.47.7";
  engineRevision = "deb287481e3ce9468f3434937ced4240a70539ca";

  releaseUrl = "https://github.com/ross96D/flutter-ci/releases/download/engine%2F${engineRevision}";

  fetchAsset =
    name: hash:
    pkgs.fetchurl {
      url = "${releaseUrl}/${name}";
      inherit hash;
    };

  engineDebugAsset = fetchAsset "engine.debug.tar.xz" "sha256-DYGzX6gU1//G2Fm1v55QUZ2T1HgDAd5DlWuROKAx8xQ=";
  engineReleaseAsset = fetchAsset "engine.release-small.tar.xz" "sha256-8YyxCwS33GE7O8fjdXV/PEMwh9cQ1pYWJfG4i1PXkj0=";
  commonAsset = fetchAsset "common.tar.xz" "sha256-IhtyRrzWfUgewP/cTMnJvp2Ja1MAxC0UB6fLHA99m/8=";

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
