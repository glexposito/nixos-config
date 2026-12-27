{ lib, inputs, ... }:
{
  options.nixos.containers.kiri = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Kiri container support.";
  };

  config.nixos.containers.kiri =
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
