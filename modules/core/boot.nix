{
  den.aspects.core.nixos =
    { pkgs, lib, ... }:
    {
      boot = {
        loader = {
          efi.canTouchEfiVariables = true;
          limine = {
            enable = true;
            efiSupport = true;
            maxGenerations = 10;
          };
        };

        kernelPackages = pkgs.linuxPackages_latest;

        kernel.sysctl = {
          "vm.swappiness" = lib.mkDefault 100;
          "vm.vfs_cache_pressure" = 50;
        };
      };
    };
}
