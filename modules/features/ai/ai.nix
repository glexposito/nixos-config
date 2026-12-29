{ inputs, ... }:
{
  # Latest release; moves only on `nix flake update`.
  flake-file.inputs.pi.url = "github:earendil-works/pi/stable";

  den.aspects.ai = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          inputs.nixpkgs-old.legacyPackages.${pkgs.stdenv.hostPlatform.system}.llama-cpp-vulkan
        ];
      };

    # Out-of-store symlinks into the repo, so edits apply without a rebuild.
    homeManager =
      { config, pkgs, ... }:
      let
        link =
          file:
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/modules/features/ai/${file}";
      in
      {
        # Pi from its upstream flake (latest release; nixpkgs lags behind). Only
        # the package is managed: models.json is linked below, and settings.json
        # stays Pi's own.
        programs.pi-coding-agent = {
          enable = true;
          package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default;
        };
        # Nix manages Pi's version, so skip its startup check for a newer release.
        home.sessionVariables.PI_SKIP_VERSION_CHECK = "1";

        xdg.configFile."llama.cpp/models.ini".source = link "models.ini";
        programs.fish = {
          shellAliases = {
            llama-serve = "llama-server --models-preset ~/.config/llama.cpp/models.ini --models-max 1";
          };
        };
        home.file.".pi/agent/models.json".source = link "pi-models.json";
        # Prime Agent (installed outside Nix) reads the same models.json format as Pi.
        home.file.".prime/agent/models.json".source = link "pi-models.json";
      };
  };
}
