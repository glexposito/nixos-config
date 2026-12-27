{ lib, config, ... }:
let
  hm = config.homeManager;
in
{
  options.nixos.containers.podman = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Podman container support.";
  };
  options.homeManager.containers.podman = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home side of podman: per-user API socket connection.";
  };

  config.nixos.containers.podman =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [ hm.containers.podman ];

      virtualisation = {
        containers = {
          enable = true;
          registries.settings.unqualified-search-registries = [ "docker.io" ];
        };
        podman = {
          enable = true;
          dockerCompat = true;
          defaultNetwork.settings.dns_enabled = true;
        };
      };

      # Rootless API socket for every user (podman-tui, lazydocker, Podman Desktop)
      systemd.user.sockets.podman.wantedBy = [ "sockets.target" ];

      environment.systemPackages = with pkgs; [
        docker-compose
        podman-desktop
        podman-tui
        lazydocker
      ];
    };

  config.homeManager.containers.podman =
    {
      config,
      osConfig,
      pkgs,
      ...
    }:
    let
      uid = osConfig.users.users.${config.home.username}.uid;
      socket = "/run/user/${toString uid}/podman/podman.sock";
    in
    {
      assertions = [
        {
          assertion = uid != null;
          message = "podman: users.users.${config.home.username}.uid must be set explicitly.";
        }
      ];

      # podman-tui only connects through podman's connection list, and the uri
      # isn't documented to expand variables, so each user gets their own UID here.
      xdg.configFile."containers/containers.conf.d/podman-tui.conf".source =
        (pkgs.formats.toml { }).generate "podman-tui.conf"
          {
            engine = {
              active_service = "local";
              service_destinations.local.uri = "unix://${socket}";
            };
          };

      # lazydocker reads DOCKER_HOST; point it at this user's rootless socket
      home.sessionVariables.DOCKER_HOST = "unix://${socket}";
    };
}
