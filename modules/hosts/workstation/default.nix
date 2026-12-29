{ den, ... }:
{
  den.hosts.x86_64-linux.workstation = {
    # Warhammer 40k: the Machine God, the spirit inside every machine.
    hostName = "omnissiah";
    monitors = [
      {
        output = "DP-3";
        width = 3840;
        height = 2160;
        refresh = 240;
        scale = 1;
      }
    ];
    users = {
      guille = { };
    };
  };

  den.aspects.workstation = {
    includes = with den.aspects; [
      core
      pc
      umbriel

      ai
      gaming
      podman
    ];

    nixos = {
      imports = [ ./_hardware-configuration.nix ];

      time.timeZone = "Pacific/Auckland";
      i18n.defaultLocale = "en_NZ.UTF-8";
      system.stateVersion = "26.05";

      # The RTL8922AE (rtw89) loses beacons with power save on.
      networking.networkmanager.wifi.powersave = false;

      hardware.amdgpu.initrd.enable = true;
      services.xserver.videoDrivers = [ "amdgpu" ];
    };
  };
}
