{
  lib,
  inputs,
  config,
  ...
}:
let
  hm = config.homeManager;
in
{
  options.homeManager.base = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home config every account gets: shell, terminals, editors, file managers, viewers, Git, theming.";
  };

  config.nixos.core = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "bak";
      # Every account gets the base home config; each feature adds its own
      # home half next to it (see e.g. modules/desktop/umbriel.nix).
      sharedModules = [ hm.base ];
    };
  };

  config.homeManager.base =
    { osConfig, ... }:
    {
      # NixOS supplies home.username and home.homeDirectory for each account.

      # Each topic sets the defaults for its own apps.
      xdg.mimeApps.enable = true;

      home.sessionPath = [ "$HOME/.local/bin" ];

      home.stateVersion = osConfig.system.stateVersion;
    };
}
