{
  pkgs ? import <nixpkgs> { },
  version ? import ./version.nix { inherit (pkgs) lib; },
}:

pkgs.stdenvNoCC.mkDerivation {
  pname = "waywingctl";
  inherit version;

  src = ../tools/waywingctl;

  nativeBuildInputs = [ pkgs.zigPackages."0.17" ];

  strictDeps = true;
  dontConfigure = true;

  preBuild = ''
    export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/zig-global-cache"
    mkdir -p "$ZIG_GLOBAL_CACHE_DIR"
  '';

  buildPhase = ''
    runHook preBuild
    zig build -Doptimize=ReleaseSmall
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 zig-out/bin/waywingctl "$out/bin/waywingctl"
    runHook postInstall
  '';

  meta = {
    description = "Control CLI for Waywing";
    mainProgram = "waywingctl";
    platforms = [ "x86_64-linux" ];
  };
}
