{ lib, ... }:
{
  options.nixos.containers.docker = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Docker container support.";
  };

  config.nixos.containers.docker =
    { pkgs, ... }:
    {
      virtualisation.docker.enable = true;

      environment.systemPackages = with pkgs; [
        docker-compose
        lazydocker
      ];
    };
}
