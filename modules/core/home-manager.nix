# Home Manager manages each user's personal settings. Den imports it.
{
  flake-file.inputs.home-manager = {
    url = "github:nix-community/home-manager";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.core = {
    nixos.home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "bak";
    };

    homeManager = { osConfig, ... }: { home.stateVersion = osConfig.system.stateVersion; };
  };
}
