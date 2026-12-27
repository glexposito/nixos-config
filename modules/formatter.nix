{
  systems = [ "x86_64-linux" ];

  # `nix fmt` formats every .nix file in the repo.
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
    };
}
