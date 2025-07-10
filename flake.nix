{
  description = "Panel for niri written in zig.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    astal.url = "github:sameoldlab/astal?ref=feat/niri";
    astal.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      flake-parts,
      astal,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      perSystem =
        { pkgs, system, ... }:
        let
          buildInputs = with astal.packages.${system}; [
            astal4
            battery
            io
            mpris
            network
            niri
            tray
            wireplumber
          ];

          nativeBuildInputs = with pkgs; [
            blueprint-compiler
            glib
            libadwaita.dev
            libxml2
            pkg-config
            sass
            wrapGAppsHook4
            zig
          ];
        in
        {
          packages.default =
            let
              deps = pkgs.callPackage ./build.zig.zon.nix { };
              zigBuildFlags = [
                "--system"
                "${deps}"
              ];

              inherit (builtins) concatStringsSep;
            in
            pkgs.stdenv.mkDerivation {
              pname = "niri-shell";
              version = "0.1.0";
              src = ./.;

              inherit buildInputs;
              nativeBuildInputs = nativeBuildInputs ++ [
                pkgs.zig.hook
              ];

              preBuild = ''
                TERM=dumb zig build resources ${concatStringsSep " " zigBuildFlags}
              '';

              inherit zigBuildFlags;

              preInstall = ''
                install -D zig-out/share/niri-shell.gresource $out/share/niri-panel/niri-shell.gresource
              '';
            };

          devShells.default = pkgs.mkShell {
            packages =
              buildInputs
              ++ nativeBuildInputs
              ++ [
                pkgs.zls
              ];

            hardeningDisable = [ "all" ];

            shellHook = ''
              export XDG_DATA_DIRS="./zig-out/share:$XDG_DATA_DIRS"
            '';
          };
        };
    };
}
