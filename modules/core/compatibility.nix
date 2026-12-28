# Lets NixOS run programs that weren't built for it.
{
  nixos.core =
    { pkgs, ... }:
    {
      programs.appimage = {
        enable = true;
        binfmt = true;
        package = pkgs.appimage-run.override { extraPkgs = p: [ p.icu ]; };
      };

      programs.nix-ld.enable = true;
      programs.nix-ld.libraries = [
        pkgs.stdenv.cc.cc.lib
        pkgs.zlib
        pkgs.openssl
      ];
    };
}
