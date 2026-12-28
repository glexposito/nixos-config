{
  den.aspects.core.nixos =
    { pkgs, lib, ... }:
    {
      boot = {
        loader = {
          systemd-boot.enable = false;
          efi.canTouchEfiVariables = true;
          limine = {
            enable = true;
            efiSupport = true;
            maxGenerations = 10;
          };
        };

        kernelPackages = pkgs.linuxPackages_zen;

        kernel.sysctl = {
          "vm.swappiness" = lib.mkDefault 100;
          "vm.vfs_cache_pressure" = 50;
        };
      };
    };
}
