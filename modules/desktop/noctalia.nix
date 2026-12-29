{ lib, config, ... }:
let
  inherit (config) noctaliaTheme;
in
{
  # Also used by the login screen (modules/pc/greetd.nix).
  options.noctaliaTheme = lib.mkOption {
    type = lib.types.str;
    default = "Gruvbox";
    description = "Noctalia colour theme for the desktop and the login screen.";
  };

  # Included by mango and umbriel, which add their own settings on top.
  config.den.aspects.noctalia = {
    nixos =
      { lib, ... }:
      {
        # Noctalia's recommended companion services.
        hardware.bluetooth.enable = lib.mkDefault true;
        services.upower.enable = lib.mkDefault true;
        services.power-profiles-daemon.enable = lib.mkDefault true;
      };

    homeManager =
      { config, pkgs, ... }:
      {
        programs.noctalia = {
          enable = true;
          settings = {
            # Colours every app below. Each app selects a theme called "noctalia" in its
            # own config.
            theme = {
              mode = "dark";
              source = "builtin";
              builtin = noctaliaTheme;
              templates = {
                builtin_ids = [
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
              default.path = "${config.home.homeDirectory}/.local/share/wallpapers/gruv-focus.png";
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
        };
      };
  };
}
