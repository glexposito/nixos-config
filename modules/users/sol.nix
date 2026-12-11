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
        # Pinned so podman.nix can build /run/user/<uid>/… at eval time.
        # Must equal this account's current UID on every host (`id -u sol`);
        # changing it would leave /home/sol owned by the old UID.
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
