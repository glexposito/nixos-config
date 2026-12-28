{ lib, ... }:
{
  options.nixos.guille = lib.mkOption {
    type = lib.types.deferredModule;
    description = "The guille account.";
  };

  config.nixos.guille =
    { pkgs, ... }:
    {
      users.users.guille = {
        isNormalUser = true;
        # Pinned so podman.nix can build /run/user/<uid>/… at eval time.
        # Must equal this account's current UID on every host (`id -u guille`);
        # changing it would leave /home/guille owned by the old UID.
        uid = 1000;
        description = "Guillermo";
        # Groups that don't exist on a host are ignored.
        extraGroups = [
          "networkmanager"
          "wheel"
          "docker"
          "kiri"
          "k3s"
          "gamemode"
        ];
        shell = pkgs.fish;
      };

      home-manager.users.guille.programs.git.settings.user = {
        name = "Guillermo";
        email = "glexposito@gmail.com";
      };
    };
}
