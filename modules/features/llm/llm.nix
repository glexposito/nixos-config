{ lib, config, ... }:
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
    description = "Home side of LLM: llama.cpp and Pi model configs.";
  };

  config.nixos.llm =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [ hm.llm ];

      environment.systemPackages = [
        # TEMP: master pin for Qwen4 (ggml-org/llama.cpp#33626, after v1.1.0).
        # Drop once nixpkgs ships a newer release.
        (pkgs.llama-cpp-vulkan.overrideAttrs {
          version = "1.1.0-unstable-2026-12-03";
          src = pkgs.fetchFromGitHub {
            owner = "ggml-org";
            repo = "llama.cpp";
            rev = "59b716523f1ba73be12a9f0f51eb4c072b7fa523";
            hash = "sha256-sgTY3x8G5wCiMdUd33k+OYpYAS4Z6Z3jnHBx0GTHZrc=";
          };
          npmDepsHash = "sha256-ogXf1Ay3TnCLbkMcXVHdZhxL3PzJdlMT+RyXpcy/Qrw=";
        })
      ];
    };

  # Out-of-store symlinks into the repo, so edits apply without a rebuild.
  config.homeManager.llm =
    { config, ... }:
    let
      link = file:
        config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/nixos-config/modules/features/llm/${file}";
    in
    {
      xdg.configFile."llama.cpp/models.ini".source = link "models.ini";
      home.file.".pi/agent/models.json".source = link "pi-models.json";
    };
}
