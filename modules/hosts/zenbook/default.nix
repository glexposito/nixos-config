{ den, ... }:
{
  den.hosts.x86_64-linux.zenbook = {
    # Warhammer 40k: a mind-wiped cyborg that serves the Omnissiah.
    hostName = "servitor";
    monitors = [
      {
        output = "eDP-1";
        width = 2880;
        height = 1800;
        refresh = 90;
        scale = 1.25;
      }
    ];
    users = {
      guille = { };
      sol = { };
    };
  };

  den.aspects.zenbook = {
    includes = with den.aspects; [
      core
      pc
      umbriel
    ];

    nixos = {
      imports = [ ./_hardware-configuration.nix ];

      time.timeZone = "Pacific/Auckland";
      i18n.defaultLocale = "en_NZ.UTF-8";
      system.stateVersion = "26.05";
    };
  };
}
