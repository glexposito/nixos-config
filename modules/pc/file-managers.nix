{ inputs, ... }:
{
  # Keep Luciole's own nixpkgs pin to use the Noctalia binary cache.
  flake-file.inputs.luciole.url = "github:noctalia-dev/luciole/cachix";

  den.aspects.pc.file-managers = {
    nixos = {
      # Trash and network folders for file managers and GTK apps. Luciole needs it.
      services.gvfs.enable = true;
    };

    homeManager = {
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
          theme = "noctalia";
          ignore_missing_fields = true;
        };
      };
    };
  };
}
