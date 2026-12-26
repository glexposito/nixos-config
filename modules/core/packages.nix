{ inputs, ... }:
{
  nixos.core =
    { pkgs, ... }:
    {
      programs.appimage = {
        enable = true;
        binfmt = true;
        package = pkgs.appimage-run.override { extraPkgs = p: [ p.icu ]; };
      };

      programs.nix-ld.enable = true;
      programs.nix-ld.libraries = [
        pkgs.stdenv.cc.cc.lib
        pkgs.zlib
        pkgs.openssl
      ];

      programs.firefox.enable = true;
      programs.fish.enable = true;
      xdg.terminal-exec = {
        enable = true;
        settings = {
          default = [ "Alacritty.desktop" ];
          GNOME = [ "kitty.desktop" ];
        };
      };

      fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
      ];

      environment.systemPackages = with pkgs; [
        # desktop
        discord
        google-chrome
        inputs.nixpkgs-old.legacyPackages.${pkgs.stdenv.hostPlatform.system}.mission-center
        resources
        vulkan-tools

        # theming
        nwg-look
        adw-gtk3
        tela-icon-theme
        capitaine-cursors

        # dev
        nodejs_24
        rustup
        cargo-nextest
        gcc
        gnumake
        nil
        inputs.nixpkgs-old.legacyPackages.${pkgs.stdenv.hostPlatform.system}.python3
        uv

        # cli tools
        btop
        fastfetch
        lm_sensors
        s-tui
      ];
    };
}
