{ lib, ... }:
{
  options.nixos.sol = lib.mkOption {
    type = lib.types.deferredModule;
    description = "The sol account.";
  };

  config.nixos.sol =
    { pkgs, ... }:
    {
      users.users.sol = {
        isNormalUser = true;
        # Declared so modules (e.g. podman) can reference it; must match the existing UID.
        uid = 1001;
        description = "Sol";
        extraGroups = [ "networkmanager" ];
        shell = pkgs.fish;
      };

      home-manager.users.sol.programs.git.settings.user = {
        name = "Sol";
        email = "sol@local";
      };
    };
}
