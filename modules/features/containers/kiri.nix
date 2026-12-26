{ lib, inputs, ... }:
{
  options.nixos.containers.kiri = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Kiri container support.";
  };

  config.nixos.containers.kiri =
    { pkgs, ... }:
    {
      imports = [ inputs.kiri.nixosModules.default ];

      services.kiri.enable = true;

      environment.systemPackages = [ pkgs.lazydocker ];
    };
}
