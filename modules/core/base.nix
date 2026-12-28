{ lib, ... }:
{
  options.nixos.core = lib.mkOption {
    type = lib.types.deferredModule;
    description = "Base every host gets: Nix settings, boot, networking, app compatibility and Home Manager.";
  };

  config.nixos.core =
    { ... }:
    {
      nixpkgs.config.allowUnfree = true;

      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };

      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 10d";
      };

      nix.optimise.automatic = true;

      zramSwap.enable = true;
      services.fstrim.enable = true;
    };
}
