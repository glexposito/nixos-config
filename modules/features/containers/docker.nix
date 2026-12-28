{
  den.aspects.docker.nixos =
    { pkgs, ... }:
    {
      virtualisation.docker.enable = true;

      environment.systemPackages = with pkgs; [
        docker-compose
        lazydocker
      ];
    };
}
