{ inputs, ... }:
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

    homeManager =
      { pkgs, ... }:
      {
        programs.devenv = {
          enable = true;
          package = inputs.nixpkgs-old.legacyPackages.${pkgs.stdenv.hostPlatform.system}.devenv;
          enableFishIntegration = true;
        };
      };
  };
}
