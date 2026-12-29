{ den, ... }:
{
  den.aspects.guille = {
    includes = [
      den.batteries.primary-user # sudo (wheel) and networkmanager
      (den.batteries.user-shell "fish")
    ];

    user = {
      # Pinned so podman.nix can build /run/user/<uid>/… at eval time.
      # Must equal this account's current UID on every host (`id -u guille`);
      # changing it would leave /home/guille owned by the old UID.
      uid = 1000;
      description = "Guillermo";
    };

    homeManager.programs.git.settings.user = {
      name = "Guillermo";
      email = "glexposito@gmail.com";
    };
  };
}
