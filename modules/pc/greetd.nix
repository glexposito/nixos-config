{ config, ... }:
{
  den.aspects.pc.nixos =
    { pkgs, ... }:
    {
      services.xserver.xkb.layout = "us";

      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          # Same theme as the desktop, set in modules/desktop/noctalia.nix.
          appearance.scheme = config.noctaliaTheme;
          session.default = "Umbriel";
          cursor.size = 24;
          keyboard.layout = "us";
        };
        cursorTheme = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Original-Ice";
        };
      };
    };
}
