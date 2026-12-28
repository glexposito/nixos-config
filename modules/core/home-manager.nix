# Turns on Home Manager, which manages each user's personal settings.
{ inputs, ... }:
{
  nixos.core = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "bak";
      # NixOS supplies home.username and home.homeDirectory for each user.
      sharedModules = [
        ({ osConfig, ... }: { home.stateVersion = osConfig.system.stateVersion; })
      ];
    };
  };
}
