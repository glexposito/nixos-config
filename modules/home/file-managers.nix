{ inputs, ... }:
{
  homeManager.base =
    { ... }:
    {
      imports = [ inputs.luciole.homeModules.default ];

      programs.luciole = {
        enable = true;
        settings.browser = {
          view_mode = "grid";
          show_hidden = true;
        };
      };

      xdg.mimeApps.defaultApplications."inode/directory" = [ "dev.noctalia.luciole.desktop" ];

      programs.yazi = {
        enable = true;
        enableFishIntegration = true;
        settings = {
          opener = {
            edit = [
              {
                run = "nvim %s";
                block = true;
              }
            ];
          };
        };
      };

      programs.superfile = {
        enable = true;
        settings = {
          editor = "nvim";
          theme = "gruvbox-dark-hard";
          ignore_missing_fields = true;
        };
      };
    };
}
