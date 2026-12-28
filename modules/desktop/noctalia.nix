{ lib, config, ... }:
{
  # Also used by the login screen (modules/core/greetd.nix).
  options.noctaliaTheme = lib.mkOption {
    type = lib.types.str;
    default = "Gruvbox";
    description = "Noctalia colour theme for the desktop and the login screen.";
  };

  # Noctalia settings shared by mango and umbriel. Mango
  # layers its own bar and plugin on top with lib.recursiveUpdate
  # (modules/desktop/mango.nix).
  options.noctaliaSettings = lib.mkOption {
    type = lib.types.functionTo (lib.types.functionTo (lib.types.functionTo lib.types.attrs));
    description = "Noctalia settings common to every compositor, given pkgs, its name and the user's home directory.";
  };

  config.noctaliaSettings = pkgs: compositor: homeDirectory: {
    # Colours every app below. Each app selects a theme called "noctalia" in its
    # own config.
    theme = {
      mode = "dark";
      source = "builtin";
      builtin = config.noctaliaTheme;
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
      default.path = "${homeDirectory}/.local/share/wallpapers/gruv-focus.png";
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
    # NixOS snowflake as the launcher icon, tinted like the other bar glyphs.
    widget.launcher = {
      custom_image = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
      custom_image_colorize = true;
    };
    dock.shadow = false;
    shell.panel.shadow = false;
  };
}
