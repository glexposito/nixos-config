{
  lib,
  config,
  inputs,
  ...
}:
let
  hm = config.homeManager;
in
{
  options.nixos.ai = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Local AI: model servers (llama.cpp) and agents (Pi, Hermes).";
  };
  options.homeManager.ai = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home side of AI: llama.cpp and Pi model configs, Pi and Hermes Agent CLIs.";
  };

  config.nixos.ai =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [ hm.ai ];

      environment.systemPackages = with pkgs; [
        llama-cpp-vulkan
      ];

      # Hermes' managed overlay: providers pinned on top of ~/.hermes/config.yaml,
      # which Hermes keeps writing itself. Changes need a rebuild.
      environment.etc."hermes/config.yaml".source = ./hermes-providers.yaml;
    };

  # Out-of-store symlinks into the repo, so edits apply without a rebuild.
  config.homeManager.ai =
    { config, pkgs, ... }:
    let
      link =
        file:
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/modules/features/ai/${file}";
    in
    {
      imports = [ inputs.hermes-agent.homeManagerModules.default ];

      # The hermes CLI on PATH, with HERMES_HOME exported (~/.hermes).
      # Configured imperatively with `hermes setup`, like Pi's ~/.pi.
      programs.hermes-agent.enable = true;

      # Pi from its upstream flake (latest release; nixpkgs lags behind). Only
      # the package is managed: models.json is linked below, and settings.json
      # stays Pi's own.
      programs.pi-coding-agent = {
        enable = true;
        package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default;
      };

      xdg.configFile."llama.cpp/models.ini".source = link "models.ini";
      home.file.".pi/agent/models.json".source = link "pi-models.json";
      # Prime Agent (installed outside Nix) reads the same models.json format as Pi.
      home.file.".prime/agent/models.json".source = link "pi-models.json";
    };
}
