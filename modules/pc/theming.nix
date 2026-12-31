{
  den.aspects.pc.theming = {
    nixos =
      { pkgs, ... }:
      {
        fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

        # Home Manager applies the GTK settings below through dconf.
        programs.dconf.enable = true;

        environment.systemPackages = with pkgs; [
          nwg-look
          adw-gtk3
          tela-icon-theme
        ];
      };

    homeManager =
      { config, pkgs, ... }:
      {
        # From github.com/AngelJumbo/gruvbox-wallpapers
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
      };
  };
}
