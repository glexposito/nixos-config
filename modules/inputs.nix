# Generates flake.nix from the inputs each module declares in `flake-file.inputs`.
# After changing one, run `nix run .#write-flake`.
# Docs: https://flake-file.denful.dev
{ inputs, ... }:
{
  imports = [ inputs.flake-file.flakeModules.dendritic ];

  flake-file = {
    description = "NixOS system configuration";

    # The ones that don't belong to a single module.
    inputs = {
      flake-file.url = "github:denful/flake-file";
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs";
      };
      # Imports every .nix file under ./modules (paths containing /_ are skipped).
      import-tree.url = "github:denful/import-tree";
    };
  };
}
