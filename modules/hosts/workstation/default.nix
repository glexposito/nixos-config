{ inputs, config, ... }:
let
  nixos = config.nixos;
in
{
  flake.nixosConfigurations.workstation = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./_hardware-configuration.nix
      nixos.core
      nixos.pc
      nixos.guille
      nixos.desktop.umbriel

      nixos.ai
      nixos.gaming
      nixos.containers.podman

      {
        networking.hostName = "omnissiah";
        time.timeZone = "Pacific/Auckland";
        i18n.defaultLocale = "en_NZ.UTF-8";
        system.stateVersion = "26.05";

        monitors = [
          {
            output = "DP-3";
            width = 3840;
            height = 2160;
            refresh = 240;
            scale = 1;
          }
        ];

        # The RTL8922AE (rtw89) loses beacons with power save on.
        networking.networkmanager.wifi.powersave = false;

        hardware.amdgpu.initrd.enable = true;
        services.xserver.videoDrivers = [ "amdgpu" ];
      }
    ];
  };
}
