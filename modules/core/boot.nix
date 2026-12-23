{ inputs, ... }:
{
  nixos.core =
    { pkgs, lib, ... }:
    {
      boot.loader.systemd-boot.enable = false;

      boot.loader.efi.canTouchEfiVariables = true;

      boot.loader.limine = {
        enable = true;
        efiSupport = true;
        maxGenerations = 10;
      };

      # CachyOS kernel (github:xddxdd/nix-cachyos-kernel), generic x86_64 build so
      # it runs on every host. The pinned overlay uses the flake's own nixpkgs, so
      # the kernel comes from its binary cache.
      nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
      boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

      nix.settings = {
        extra-substituters = [ "https://cache.lantian.pub/lantian" ];
        extra-trusted-public-keys = [
          "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        ];
      };

      boot.kernel.sysctl = {
        "vm.swappiness" = lib.mkDefault 100;
        "vm.vfs_cache_pressure" = 50;
      };
    };
}
