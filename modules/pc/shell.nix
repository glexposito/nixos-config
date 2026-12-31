{
  den.aspects.pc.shell = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.fastfetch ];
      };

    homeManager =
      { host, pkgs, ... }:
      {
        programs.fish = {
          enable = true;
          interactiveShellInit = ''
            set fish_greeting
          '';
          shellAliases = {
            cat = "bat";
            nfu = "nix flake update --flake ~/nixos-config";
            # Rebuilds the machine it runs on.
            nrs = "sudo nixos-rebuild switch --flake ~/nixos-config#${host.name}";
            ff = "fastfetch -c ${pkgs.fastfetch}/share/fastfetch/presets/examples/13.jsonc";
          };
          # Runs the login tests in modules/tests/ and shows each step.
          functions.ntest = builtins.readFile ../tests/ntest.fish;
        };

        # Full preset for plain `fastfetch`; the ff alias shows a shorter one.
        xdg.configFile."fastfetch/config.jsonc".source =
          "${pkgs.fastfetch}/share/fastfetch/presets/examples/6.jsonc";

        programs.cava = {
          enable = true;
          settings = {
            general.framerate = 60;
            # Quotes are part of the value: Noctalia looks for exactly theme="noctalia".
            color.theme = ''"noctalia"'';
            smoothing = {
              noise_reduction = 85;
              monstercat = 1;
              gravity = 120;
            };
            eq = {
              "1" = 0.8;
              "2" = 0.9;
              "3" = 1.0;
              "4" = 1.1;
              "5" = 1.2;
            };
          };
        };

        programs.bat = {
          enable = true;
          # Uses the terminal's colours.
          config.theme = "ansi";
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
          presets = [
            "bracketed-segments"
            "nerd-font-symbols"
          ];
        };
      };
  };
}
