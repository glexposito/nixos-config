{
  homeManager.base =
    { pkgs, ... }:
    {
      programs.fish = {
        enable = true;
        interactiveShellInit = ''
          set fish_greeting
        '';
        shellAliases = {
          cat = "bat";
          grep = "rg";
          nfu = "nix flake update --flake ~/nixos-config";
          nrs-w = "sudo nixos-rebuild switch --flake ~/nixos-config#workstation";
          nrs-z = "sudo nixos-rebuild switch --flake ~/nixos-config#zenbook";
          ff = "fastfetch -c ${pkgs.fastfetch}/share/fastfetch/presets/examples/32.jsonc";
        };
      };

      programs.devenv = {
        enable = true;
        enableFishIntegration = true;
      };

      programs.bat = {
        enable = true;
        config.theme = "kanagawa";
        themes.kanagawa = {
          src = pkgs.vimPlugins.kanagawa-nvim;
          file = "extras/tmTheme/kanagawa.tmTheme";
        };
      };

      programs.eza = {
        enable = true;
        icons = "auto";
        enableFishIntegration = true;
      };

      programs.fd.enable = true;
      programs.fzf.enable = true;
      programs.ripgrep.enable = true;

      programs.starship = {
        enable = true;
        presets = [ "pure-preset" ];
        # NixOS snowflake (Nerd Font U+F313) before the preset's prompt symbol.
        settings.character = {
          success_symbol = "[ ❯](purple)";
          error_symbol = "[ ❯](red)";
        };
      };
    };
}
