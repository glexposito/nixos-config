{ inputs, ... }:
{
  nixos.pc =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        nodejs_24
        rustup
        cargo-nextest
        gcc
        gnumake
        python3
        uv
      ];
    };

  homeManager.pc =
    { pkgs, ... }:
    {
      programs.devenv = {
        enable = true;
        package = inputs.nixpkgs-old.legacyPackages.${pkgs.stdenv.hostPlatform.system}.devenv;
        enableFishIntegration = true;
      };
    };
}
