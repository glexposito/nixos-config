{
  nixos.core =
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
}
