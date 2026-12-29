{
  den.aspects.pc.viewers = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.miro ];
      };

    homeManager = {
      programs.swayimg.enable = true;

      # The miro package ships no .desktop file.
      xdg.desktopEntries.miro-pdf = {
        name = "Miro";
        exec = "miro-pdf %f";
        mimeType = [ "application/pdf" ];
      };

      xdg.mimeApps.defaultApplications = {
        "image/*" = "swayimg.desktop";
        "application/pdf" = "miro-pdf.desktop";
      };
    };
  };
}
