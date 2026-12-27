{ inputs, ... }:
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
          nfu = "nix flake update --flake ~/nixos-config";
          nrs-w = "sudo nixos-rebuild switch --flake ~/nixos-config#workstation";
          nrs-z = "sudo nixos-rebuild switch --flake ~/nixos-config#zenbook";
          ff = "fastfetch -c ${pkgs.fastfetch}/share/fastfetch/presets/examples/32.jsonc";
        };
      };

      programs.devenv = {
        enable = true;
        package = inputs.nixpkgs-old.legacyPackages.${pkgs.stdenv.hostPlatform.system}.devenv;
        enableFishIntegration = true;
      };

      programs.bat = {
        enable = true;
        config.theme = "gruvbox-dark";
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
}
