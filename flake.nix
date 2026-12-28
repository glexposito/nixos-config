{
  description = "NixOS system configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Previous revision, for packages that fail to build in the current one:
    # devenv, llama-cpp-vulkan. Drop once they are fixed.
    nixpkgs-old.url = "github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    # Imports every .nix file under ./modules (paths containing /_ are skipped).
    import-tree.url = "github:denful/import-tree";
    # Builds the hosts from the features ("aspects") in ./modules.
    den.url = "github:denful/den";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lazyvim = {
      url = "github:pfassina/lazyvim-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mango = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # No nixpkgs follows: it would miss umbriel.cachix.org. The cachix branch
    # only tracks commits whose binaries are already in that cache.
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    # Keep Luciole's own nixpkgs pin to use the Noctalia binary cache.
    luciole.url = "github:noctalia-dev/luciole/cachix";
    # Latest release; moves only on `nix flake update`.
    pi.url = "github:earendil-works/pi/stable";
    kiri = {
      url = "github:libracoder/kiri";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
