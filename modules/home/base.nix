{ lib, ... }:
{
  options.homeManager.base = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home config every account gets: shell, terminals, editors, file managers, Git, theming.";
  };

  config.homeManager.base =
    { config, pkgs, ... }:
    let
      firefoxDesktop = [ "firefox.desktop" ];
      zedDesktop = [ "dev.zed.Zed.desktop" ];
    in
    {
      # NixOS supplies home.username and home.homeDirectory for each account.

      home.file.".local/share/wallpapers/nix-binary-black.png".source =
        "${pkgs.nixos-artwork.wallpapers.binary-black}/share/backgrounds/nixos/nix-wallpaper-binary-black.png";
      # 4K redraw of nixos-artwork's dracula wallpaper, which only ships at 1080p.
      home.file.".local/share/wallpapers/nix-dracula.png".source =
        pkgs.runCommand "nix-dracula-4k.png" { nativeBuildInputs = [ pkgs.imagemagick pkgs.librsvg ]; } ''
          rsvg-convert -w 380 ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg -o logo.png
          magick -size 3840x2160 xc:'#282a36' logo.png -gravity center -composite $out
        '';

      gtk = {
        enable = true;
        iconTheme = {
          package = pkgs.tela-icon-theme;
          name = "Tela-dracula-dark";
        };
        colorScheme = "dark";
      };

      # gtk.cursorTheme only tells GTK apps which cursor to render -- it doesn't
      # export XCURSOR_THEME/XCURSOR_SIZE, which is what Wayland compositors use
      # for the actual system cursor. home.pointerCursor sets both (env vars +
      # GTK), so it applies compositor-agnostically instead of needing each
      # compositor's own mechanism (Hyprland gets this from caelestia-dots'
      # `env = XCURSOR_THEME,...` in hypr/hyprland/env.lua; mango has no
      # equivalent of its own).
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

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "application/pdf" = firefoxDesktop;
          "application/toml" = zedDesktop;
          "application/xhtml+xml" = firefoxDesktop;
          "image/avif" = firefoxDesktop;
          "image/bmp" = firefoxDesktop;
          "image/gif" = firefoxDesktop;
          "image/jpeg" = firefoxDesktop;
          "image/png" = firefoxDesktop;
          "image/svg+xml" = firefoxDesktop;
          "image/webp" = firefoxDesktop;
          "image/x-icon" = firefoxDesktop;
          "text/html" = firefoxDesktop;
          "x-scheme-handler/http" = firefoxDesktop;
          "x-scheme-handler/https" = firefoxDesktop;
          "x-scheme-handler/discord-464069837237518357" = [
            "discord-464069837237518357.desktop"
          ];
          "x-scheme-handler/jetbrains" = [ "jetbrainsd.desktop" ];
        };
      };

      home.sessionPath = [ "$HOME/.local/bin" ];

      home.stateVersion = "26.05";
    };
}
