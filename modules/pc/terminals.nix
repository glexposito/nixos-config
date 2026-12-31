{
  den.aspects.pc.terminals = {
    nixos.xdg.terminal-exec = {
      enable = true;
      settings = {
        default = [ "Alacritty.desktop" ];
      };
    };

    homeManager =
      { config, lib, ... }:
      {
        # Noctalia writes this theme after the first login, but Home Manager checks
        # Ghostty's config before that and fails if the file is missing.
        home.activation.ghosttyTheme = lib.hm.dag.entryBetween [ "onFilesChange" ] [ "writeBoundary" ] ''
          run mkdir -p "${config.xdg.configHome}/ghostty/themes"
          run touch "${config.xdg.configHome}/ghostty/themes/noctalia"
        '';

        programs.ghostty = {
          enable = true;
          settings = {
            theme = "noctalia";
            background-opacity = 0.95;
            background-opacity-cells = true;
            window-padding-x = 10;
            maximize = true;
            gtk-single-instance = true;
            window-inherit-working-directory = false;
            quit-after-last-window-closed = true;
            quit-after-last-window-closed-delay = "10m";
          };
        };

        programs.alacritty = {
          enable = true;
          settings = {
            general.import = [ "~/.config/alacritty/themes/noctalia.toml" ];
            font = {
              normal.family = "JetBrainsMono Nerd Font";
              size = 12;
            };
            window = {
              opacity = 0.9;
              padding = {
                x = 10;
                y = 10;
              };
            };
            cursor = {
              style = {
                shape = "Block";
                blinking = "On";
              };
              blink_interval = 500;
              blink_timeout = 0;
            };
            selection.save_to_clipboard = true;
          };
        };

        programs.kitty = {
          enable = true;
          extraConfig = "include themes/noctalia.conf";
          font = {
            name = "JetBrainsMono Nerd Font";
            size = 12;
          };
          settings = {
            background_opacity = "0.95";
            window_padding_width = 10;
            hide_window_decorations = true;
            # kitty saves a compositor's tiled state as "maximized" and restores it on
            # every launch, so new windows cover the workspace instead of tiling.
            remember_window_size = false;
            cursor_trail = 3;
            cursor_trail_decay = "0.1 0.4";
            cursor_trail_start_threshold = 2;
          };
        };
      };
  };
}
