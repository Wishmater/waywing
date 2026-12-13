# Single source of truth for the app version: pubspec.yaml.
#
# Every nix file that needs the version imports this instead of hardcoding it,
# so a release only has to edit pubspec.yaml.
{ lib }:
let
  lines = lib.splitString "\n" (builtins.readFile ../pubspec.yaml);
  line = lib.findFirst (l: lib.hasPrefix "version:" l)
    (throw "nix/version.nix: no version line in pubspec.yaml")
    lines;
in
lib.trim (lib.removePrefix "version:" line)
