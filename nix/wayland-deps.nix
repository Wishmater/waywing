{
  pkgs ? import <nixpkgs> { },
}:

let
  lib = pkgs.lib;
  waylandDir = ../wayland;

  # zig.fetchDeps only needs the Zig package manifest, graph and sources.
  src = lib.cleanSourceWith {
    src = waylandDir;
    name = "wayland-src";
    filter =
      path: _type:
      let
        relative = lib.removePrefix (toString waylandDir + "/") (toString path);
      in
      relative == "build.zig"
      || relative == "build.zig.zon"
      || relative == "src"
      || lib.hasPrefix "src/" relative;
  };
in
pkgs.zig.fetchDeps {
  pname = "waywing-wayland-deps";
  version = "0.0.0";
  inherit src;
  hash = "sha256-PbSKOAmJ0xp3fNWpfxobWpv2YN0TeoDZfu0Ay3ldP4k=";
}
