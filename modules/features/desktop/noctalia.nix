{ lib, ... }:
{
  # Noctalia settings shared by the mango and umbriel profiles. Each one
  # layers its own bar and launcher on top with lib.recursiveUpdate
  # (modules/features/desktop/{mango,umbriel}.nix).
  options.noctaliaSettings = lib.mkOption {
    type = lib.types.functionTo (lib.types.functionTo lib.types.attrs);
    description = "Noctalia settings common to every compositor, given its name and the user's home directory.";
  };

  config.noctaliaSettings = compositor: homeDirectory: {
    # Colours every app below. Each app selects a theme called "noctalia" in its
    # own config. The login screen (modules/core/greetd.nix) uses `builtin` too.
    theme = {
      mode = "dark";
      source = "builtin";
      builtin = "Gruvbox";
      templates = {
        builtin_ids = [
          compositor
          "gtk3"
          "gtk4"
          "luciole"
          "cava"
          "ghostty"
          "alacritty"
          "kitty"
        ];
        # Downloaded by Noctalia, not pinned by Nix.
        community_ids = [
          "superfile"
        ];
      };
    };
    wallpaper = {
      enabled = true;
      # Noctalia's docs say this should be an absolute path -- it's a
      # QML app, not a shell, so it never expands "~".
      default.path = "${homeDirectory}/.local/share/wallpapers/this-wallpaper-is-not-available.png";
    };
    location = {
      auto_locate = false;
      address = "Auckland, New Zealand";
    };
    weather = {
      enabled = true;
      unit = "celsius";
    };
    idle.behavior = {
      lock = {
        timeout = 600;
        action = "lock";
        enabled = true;
      };
      lock-and-suspend = {
        timeout = 900;
        action = "lock_and_suspend";
        enabled = true;
      };
    };
    bar.default = {
      shadow = false;
      contact_shadow = false;
      scale = 1.10;
      # Defaults to 100 (inset from each screen edge); 0 makes the bar
      # span the full screen width edge-to-edge.
      margin_ends = 0;
    };
    widget.media.hide_when_no_media = true;
    dock.shadow = false;
    shell.panel.shadow = false;
  };
}
