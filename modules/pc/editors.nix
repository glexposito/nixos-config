{ inputs, ... }:
{
  flake-file.inputs.lazyvim = {
    url = "github:pfassina/lazyvim-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.pc.editors = {
    nixos =
      { pkgs, ... }:
      {
        # Nix language server, used by Zed.
        environment.systemPackages = [ pkgs.nixd ];
      };

    homeManager =
      { pkgs, ... }:
      {
        imports = [ inputs.lazyvim.homeManagerModules.default ];

        programs.zed-editor = {
          enable = true;
          extensions = [ "nix" ];
          userSettings = {
            theme = "Gruvbox Dark";
            # Zed's Nix extension starts both nil and nixd by default.
            languages.Nix.language_servers = [
              "nixd"
              "!nil"
            ];
          };
        };

        programs.neovim.defaultEditor = true;
        # xdg-open ignores Terminal=true, so Neovim would start without a window.
        xdg.desktopEntries."org.neovim.nvim" = {
          name = "Neovim";
          genericName = "Text Editor";
          icon = "nvim";
          exec = "xdg-terminal-exec nvim %F";
          categories = [
            "Utility"
            "TextEditor"
            "Development"
          ];
          mimeType = [ "text/plain" ];
        };
        xdg.mimeApps.defaultApplications = {
          "text/*" = "org.neovim.nvim.desktop";
          "application/json" = "org.neovim.nvim.desktop";
          "application/sql" = "org.neovim.nvim.desktop";
          "application/toml" = "org.neovim.nvim.desktop";
          "application/xml" = "org.neovim.nvim.desktop";
          "application/yaml" = "org.neovim.nvim.desktop";
        };
        programs.lazyvim = {
          enable = true;
          extras.lang = {
            nix.enable = true;
            rust.enable = true;
          };
          extraPackages = with pkgs; [
            lua-language-server
            nil
            nixfmt
            shfmt
            stylua
          ];
          plugins.custom = ''
            return {
              { "ellisonleao/gruvbox.nvim", dir = "${pkgs.vimPlugins.gruvbox-nvim}" },
              { "LazyVim/LazyVim", opts = { colorscheme = "gruvbox" } },
              -- The Nix extra turns on the statix linter.
              { "mfussenegger/nvim-lint", opts = { linters_by_ft = { nix = {} } } },
              -- Full path: rustup's own rust-analyzer proxy comes first in PATH.
              { "mrcjkb/rustaceanvim", opts = { server = { cmd = { "${pkgs.rust-analyzer}/bin/rust-analyzer" } } } },
            }
          '';
        };
      };
  };
}
