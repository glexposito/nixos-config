{
  nixos.core =
    { pkgs, ... }:
    {
      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          appearance.scheme = "Gruvbox";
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
