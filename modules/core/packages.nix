{
  nixos.core =
    { lib, pkgs, ... }:
    let
      inherit (pkgs.discord) unwrappedDiscord;

      # Remove this backport once the nixpkgs pin includes NixOS/nixpkgs#596428.
      discord =
        if
          unwrappedDiscord.version != "1.0.171"
          || lib.hasInfix "localModulesRoot" unwrappedDiscord.postInstall
        then
          pkgs.discord
        else
          pkgs.discord.override {
            unwrappedDiscord = unwrappedDiscord.overrideAttrs (oldAttrs: {
              nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [ pkgs.jq ];
              postInstall = oldAttrs.postInstall + ''
                app="$out/opt/Discord"
                jq --arg root "$app/modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
                  "$app/resources/build_info.json" > build_info.json
                install -m444 build_info.json "$app/resources/build_info.json"
              '';
            });
          };
    in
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
          default = [ "kitty.desktop" ];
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
        mission-center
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
        python3
        uv

        # cli tools
        btop
        fastfetch
        lm_sensors
        s-tui
      ];
    };
}
