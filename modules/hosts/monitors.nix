{
  den.schema.host =
    { lib, ... }:
    {
      # Set per host; the mango and umbriel home configs render it into each
      # compositor's own format.
      options.monitors = lib.mkOption {
        type = lib.types.listOf (
          lib.types.submodule {
            options = {
              output = lib.mkOption { type = lib.types.str; };
              width = lib.mkOption { type = lib.types.ints.unsigned; };
              height = lib.mkOption { type = lib.types.ints.unsigned; };
              refresh = lib.mkOption { type = lib.types.ints.unsigned; };
              # Top-left corner in the desktop layout. Set these when a host has
              # more than one monitor, or they overlap.
              x = lib.mkOption {
                type = lib.types.int;
                default = 0;
              };
              y = lib.mkOption {
                type = lib.types.int;
                default = 0;
              };
              scale = lib.mkOption {
                # Int or float (1 vs 1.25), passed through untouched: the
                # renderers toString it into compositor configs.
                type = lib.types.oneOf [
                  lib.types.ints.unsigned
                  lib.types.float
                ];
                default = 1;
              };
            };
          }
        );
        default = [ ];
      };
    };
}
