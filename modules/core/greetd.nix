{ config, ... }:
let
  # Same theme as the desktop, set in modules/features/desktop/noctalia.nix.
  inherit (config.noctaliaSettings "" "") theme;
in
{
  nixos.core =
    { pkgs, ... }:
    {
      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          appearance.scheme = theme.builtin;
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
