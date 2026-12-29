{
  den.aspects.pc.browsers = {
    nixos =
      { pkgs, ... }:
      {
        programs.firefox.enable = true;
        environment.systemPackages = [ pkgs.google-chrome ];
      };

    homeManager.xdg.mimeApps.defaultApplications = {
      "application/xhtml+xml" = "firefox.desktop";
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
    };
  };
}
