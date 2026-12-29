{ den, ... }:
{
  den.aspects.sol = {
    includes = [ (den.batteries.user-shell "fish") ];

    user = {
      # Pinned so podman.nix can build /run/user/<uid>/… at eval time.
      # Must equal this account's current UID on every host (`id -u sol`);
      # changing it would leave /home/sol owned by the old UID.
      uid = 1001;
      description = "Sol";
      extraGroups = [ "networkmanager" ];
    };

    homeManager.programs.git.settings.user = {
      name = "Sol";
      email = "sol@local";
    };
  };
}
