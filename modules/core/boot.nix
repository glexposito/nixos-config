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

      # CachyOS kernel (github:xddxdd/nix-cachyos-kernel). x86_64-v3 build: every
      # host's CPU supports v3 (AVX2); a new host without it would not boot this.
      # The pinned overlay uses the flake's own nixpkgs, so the kernel comes from
      # its binary cache.
      nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
      boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;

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
