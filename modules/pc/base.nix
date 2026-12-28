# What any computer you sit at gets, on top of the core aspect. The topic files next
# to this one, such as browsers.nix and shell.nix, add to the same aspect.
{
  den.aspects.pc.homeManager = {
    # Each topic sets the defaults for its own apps.
    xdg.mimeApps.enable = true;

    home.sessionPath = [ "$HOME/.local/bin" ];
  };
}
