# What any computer you sit at gets, on top of the core aspect. The topic files next
# to this one are nested aspects, such as pc.browsers and pc.shell.
{ den, ... }:
{
  # `_` is every aspect nested under pc. To leave one out, add
  # `excludes = [ den.aspects.pc.<name> ];` to the host. To pick only some,
  # list them instead of pc, and include pc.base.
  den.aspects.pc.includes = [ den.aspects.pc._ ];

  den.aspects.pc.base = {
    nixos = {
      hardware.graphics.enable = true;

      environment.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        MESA_VK_IGNORE_CONFORMANCE_WARNING = "1";
      };
    };

    homeManager = {
      # Each topic sets the defaults for its own apps.
      xdg.mimeApps.enable = true;

      home.sessionPath = [ "$HOME/.local/bin" ];
    };
  };
}
