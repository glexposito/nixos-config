# Registers the VM tests in tests/ with the flake. Run all checks with:
#   nix flake check --keep-going
# To build one check and inspect its screenshots:
#   nix build .#checks.x86_64-linux.umbriel-login
#   nix build .#checks.x86_64-linux.mango-login
# Screenshots end up in ./result.
{
  config,
  den,
  lib,
  ...
}:
let
  system = "x86_64-linux";
  testUser = "test";
  testUid = 1000;
  compositors = [
    "umbriel"
    "mango"
  ];
in
{
  # One host per compositor, with no physical hardware configuration.
  den.hosts.${system} = lib.listToAttrs (
    map (compositor: {
      name = "test-${compositor}";
      value = {
        # Keeps it out of nixosConfigurations.
        intoAttr = [ ];
        users.${testUser} = { };
      };
    }) compositors
  );

  den.aspects =
    {
      # An isolated account receives the shared desktop configuration in each VM.
      ${testUser} = {
        includes = [ (den.batteries.user-shell "fish") ];
        user = {
          uid = testUid;
          description = "Desktop login test";
        };
      };
    }
    // lib.listToAttrs (
      map (compositor: {
        name = "test-${compositor}";
        value = {
          includes = [
            den.aspects.core
            den.aspects.pc
            den.aspects.${compositor}
          ];
          nixos.system.stateVersion = "26.05";
        };
      }) compositors
    );

  perSystem =
    { pkgs, ... }:
    {
      checks = lib.listToAttrs (
        map (compositor: {
          name = "${compositor}-login";
          value = pkgs.testers.runNixOSTest (
            import ../tests/login.nix {
              inherit compositor testUser testUid;
              hostModule = config.den.hosts.${system}."test-${compositor}".mainModule;
            }
          );
        }) compositors
      );
    };
}
