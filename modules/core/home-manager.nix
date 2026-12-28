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
      # home half next to it (see e.g. modules/features/desktop/umbriel.nix).
      sharedModules = [ hm.base ];
    };
  };

  config.homeManager.base =
    { osConfig, ... }:
    {
      # NixOS supplies home.username and home.homeDirectory for each account.

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "application/xhtml+xml" = "firefox.desktop";
          "text/html" = "firefox.desktop";
          "x-scheme-handler/http" = "firefox.desktop";
          "x-scheme-handler/https" = "firefox.desktop";
          "x-scheme-handler/discord-464069837237518357" = "discord-464069837237518357.desktop";
        };
      };

      home.sessionPath = [ "$HOME/.local/bin" ];

      home.stateVersion = osConfig.system.stateVersion;
    };
}
