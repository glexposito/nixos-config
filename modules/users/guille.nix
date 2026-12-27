{ lib, ... }:
{
  options.nixos.guille = lib.mkOption {
    type = lib.types.deferredModule;
    description = "The guille account.";
  };

  config.nixos.guille =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      users.users.guille = {
        isNormalUser = true;
        # Pinned so podman.nix can build /run/user/<uid>/… at eval time.
        # Must equal this account's current UID on every host (`id -u guille`);
        # changing it would leave /home/guille owned by the old UID.
        uid = 1000;
        description = "Guillermo";
        extraGroups = [
          "networkmanager"
          "wheel"
        ]
        ++ lib.optional config.virtualisation.docker.enable "docker"
        ++ lib.optional (config.services.kiri.enable or false) "kiri"
        ++ lib.optional config.services.k3s.enable "k3s"
        ++ lib.optional config.programs.gamemode.enable "gamemode";
        shell = pkgs.fish;
      };

      home-manager.users.guille.programs.git.settings.user = {
        name = "Guillermo";
        email = "glexposito@gmail.com";
      };
    };
}
