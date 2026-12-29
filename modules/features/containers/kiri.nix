{ inputs, ... }:
{
  flake-file.inputs.kiri = {
    url = "github:libracoder/kiri";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Every user on the host gets this, and it's close to root access.
  den.aspects.kiri.provides.to-users.user.extraGroups = [ "kiri" ];

  den.aspects.kiri.nixos =
    { pkgs, ... }:
    {
      imports = [ inputs.kiri.nixosModules.default ];

      services.kiri.enable = true;

      # Kiri doesn't detect the NixOS firewall, so let its containers reach
      # its DNS and build image mirror on the host.
      networking.firewall.interfaces."kiri+" = {
        allowedTCPPorts = [
          53
          47391
        ];
        allowedUDPPorts = [ 53 ];
      };

      environment.systemPackages = [ pkgs.lazydocker ];
    };
}
