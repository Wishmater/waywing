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
  hash = "sha256-Iuvwqf8oafhi6T7Nh/yW9Ne3W1N0v2CQHbVdSHiYLmI=";
}
