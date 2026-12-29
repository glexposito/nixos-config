{
  # Every user on the host gets this, and it's close to root access.
  den.aspects.docker.provides.to-users.user.extraGroups = [ "docker" ];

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
