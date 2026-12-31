# Lets NixOS run programs that weren't built for it.
{
  den.aspects.core.nixos =
    { pkgs, ... }:
    {
      programs.appimage = {
        enable = true;
        binfmt = true;
        package = pkgs.appimage-run.override { extraPkgs = p: [ p.icu ]; };
      };

      programs.nix-ld = {
        enable = true;
        libraries = [
          pkgs.stdenv.cc.cc.lib
          pkgs.zlib
          pkgs.openssl
        ];
      };
    };
}
