{
  description = "Waywing";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-linux" ] (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        build = import ./nix/build.nix { inherit pkgs; };
        gtk = import ./nix/gtk.nix { inherit pkgs; };
        waylandDeps = import ./nix/wayland-deps.nix { inherit pkgs; };
        waywingctl = import ./nix/waywingctl.nix {
          inherit pkgs;
          version = "0.0.20";
        };
        dev-shell = import ./nix/dev-shell.nix { inherit pkgs; };
      in {
        packages = {
          default = build; # filo Wayland host
          waywing = build;
          gtk = gtk; # compile-only GTK runner build
          waywing-gtk = gtk;
          # Pinned Zig dependencies of wayland/, built to check the fetch hash.
          wayland-deps = waylandDeps;
          inherit waywingctl;
        };

        devShells.default = dev-shell;
      });
}
