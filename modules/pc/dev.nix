{
  den.aspects.pc.dev = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          nodejs
          rustup
          cargo-nextest
          gcc
          gnumake
          python3
          uv
        ];
      };

    homeManager.programs.devenv = {
      enable = true;
      enableFishIntegration = true;
    };
  };
}
