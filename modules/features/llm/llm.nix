{ lib, config, inputs, ... }:
let
  hm = config.homeManager;
in
{
  options.nixos.llm = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Local LLM inference: llama.cpp (Vulkan).";
  };
  options.homeManager.llm = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Home side of LLM: llama.cpp and Pi model configs, Pi and Hermes Agent CLIs.";
  };

  config.nixos.llm =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [ hm.llm ];

      environment.systemPackages = with pkgs; [
        llama-cpp-vulkan
      ];

      # Hermes' managed overlay: providers pinned on top of ~/.hermes/config.yaml,
      # which Hermes keeps writing itself. Changes need a rebuild.
      environment.etc."hermes/config.yaml".source = ./hermes-providers.yaml;
    };

  # Out-of-store symlinks into the repo, so edits apply without a rebuild.
  config.homeManager.llm =
    { config, pkgs, ... }:
    let
      link = file:
        config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/nixos-config/modules/features/llm/${file}";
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
    };
}
