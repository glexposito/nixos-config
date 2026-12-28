# What any computer you sit at gets, on top of nixos.core. The topic files next
# to this one, such as browsers.nix and shell.nix, fill in both groups.
{ lib, config, ... }:
let
  hm = config.homeManager;
in
{
  options.nixos.pc = lib.mkOption {
    type = lib.types.deferredModule;
    description = "System settings for any computer you sit at.";
  };
  options.homeManager.pc = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Personal settings for every user of those computers.";
  };

  config.nixos.pc.home-manager.sharedModules = [ hm.pc ];

  config.homeManager.pc = {
    # Each topic sets the defaults for its own apps.
    xdg.mimeApps.enable = true;

    home.sessionPath = [ "$HOME/.local/bin" ];
  };
}
