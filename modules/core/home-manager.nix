# Home Manager manages each user's personal settings. Den imports it.
{
  den.aspects.core = {
    nixos.home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "bak";
    };

    homeManager = { osConfig, ... }: { home.stateVersion = osConfig.system.stateVersion; };
  };
}
