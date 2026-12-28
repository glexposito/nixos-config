{ lib, ... }:
{
  options.homeManager.base = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home config every account gets: shell, terminals, editors, file managers, Git, theming.";
  };

  config.homeManager.base =
    {
      config,
      osConfig,
      pkgs,
      ...
    }:
    {
      # NixOS supplies home.username and home.homeDirectory for each account.

      home.file.".local/share/wallpapers/nix-binary-black.png".source =
        "${pkgs.nixos-artwork.wallpapers.binary-black}/share/backgrounds/nixos/nix-wallpaper-binary-black.png";
      # From github.com/AngelJumbo/gruvbox-wallpapers
      home.file.".local/share/wallpapers/this-wallpaper-is-not-available.png".source =
        ../../assets/wallpapers/this-wallpaper-is-not-available.png;
      home.file.".local/share/wallpapers/gruv-focus.png".source = ../../assets/wallpapers/gruv-focus.png;

      gtk = {
        enable = true;
        iconTheme = {
          package = pkgs.tela-icon-theme;
          name = "Tela-brown-dark";
        };
        colorScheme = "dark";
      };

      # gtk.cursorTheme only tells GTK apps which cursor to render -- it doesn't
      # export XCURSOR_THEME/XCURSOR_SIZE, which is what Wayland compositors use
      # for the actual system cursor. home.pointerCursor sets both (env vars +
      # GTK), so it applies compositor-agnostically instead of needing each
      # compositor's own mechanism (mango has none).
      home.pointerCursor = {
        enable = true;
        package = pkgs.bibata-cursors;
        name = "Bibata-Original-Ice";
        size = 24;
        gtk.enable = true;
      };

      # home.pointerCursor only writes these into hm-session-vars.sh/.fish, which
      # a login shell sources -- but greetd launches compositors directly with no
      # shell involved, so that file never runs. systemd --user (which greetd's
      # session goes through) reads ~/.config/environment.d/*.conf regardless of
      # shell, so write it there too to actually guarantee the compositor sees it.
      xdg.configFile."environment.d/90-cursor.conf".text = ''
        XCURSOR_THEME=${config.home.pointerCursor.name}
        XCURSOR_SIZE=${toString config.home.pointerCursor.size}
      '';

      programs.swayimg.enable = true;

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "image/*" = "swayimg.desktop";
          "text/*" = "org.neovim.nvim.desktop";
          "application/json" = "org.neovim.nvim.desktop";
          "application/sql" = "org.neovim.nvim.desktop";
          "application/toml" = "org.neovim.nvim.desktop";
          "application/xml" = "org.neovim.nvim.desktop";
          "application/yaml" = "org.neovim.nvim.desktop";
          "application/pdf" = "firefox.desktop";
          "application/xhtml+xml" = "firefox.desktop";
          "text/html" = "firefox.desktop";
          "x-scheme-handler/http" = "firefox.desktop";
          "x-scheme-handler/https" = "firefox.desktop";
          "x-scheme-handler/discord-464069837237518357" = "discord-464069837237518357.desktop";
        };
      };

      home.sessionPath = [ "$HOME/.local/bin" ];

      home.stateVersion = osConfig.system.stateVersion;
    };
}
