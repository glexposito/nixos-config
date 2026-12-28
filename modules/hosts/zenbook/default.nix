{ inputs, config, ... }:
let
  nixos = config.nixos;
in
{
  flake.nixosConfigurations.zenbook = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./_hardware-configuration.nix
      nixos.core
      nixos.pc
      nixos.guille
      nixos.sol
      nixos.desktop.umbriel

      {
        networking.hostName = "servitor";
        time.timeZone = "Pacific/Auckland";
        i18n.defaultLocale = "en_NZ.UTF-8";
        system.stateVersion = "26.05";

        monitors = [
          {
            output = "eDP-1";
            width = 2880;
            height = 1800;
            refresh = 90;
            scale = 1.25;
          }
        ];
      }
    ];
  };
}
