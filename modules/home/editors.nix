{
  homeManager.base =
    { pkgs, ... }:
    {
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

      programs.micro = {
        enable = true;
        settings = {
          colorscheme = "gruvbox-tc";
          diffgutter = true;
        };
      };

      programs.neovim = {
        enable = true;
        defaultEditor = true;
        plugins = with pkgs.vimPlugins; [
          gruvbox-nvim
          nvim-treesitter.withAllGrammars
          nvim-lspconfig
          blink-cmp
          fzf-lua
          gitsigns-nvim
          which-key-nvim
          nvim-tree-lua
          nvim-web-devicons
        ];
        extraPackages = [ pkgs.nixd ];
        initLua = ''
          -- nvim-tree replaces the built-in file explorer.
          vim.g.loaded_netrw = 1
          vim.g.loaded_netrwPlugin = 1

          vim.g.mapleader = " "
          vim.cmd.colorscheme("gruvbox")

          -- pcall: filetypes without a grammar keep the regular highlighting.
          vim.api.nvim_create_autocmd("FileType", {
            callback = function() pcall(vim.treesitter.start) end,
          })

          require("blink.cmp").setup({
            cmdline = {
              keymap = { ["<Tab>"] = { "show", "accept" } },
              completion = { menu = { auto_show = true } },
            },
          })
          -- Full path: rustup's own rust-analyzer proxy comes first in PATH.
          vim.lsp.config("rust_analyzer", { cmd = { "${pkgs.rust-analyzer}/bin/rust-analyzer" } })
          vim.lsp.enable({ "nixd", "rust_analyzer" })
          require("nvim-tree").setup()

          vim.keymap.set("n", "<leader>f", "<cmd>FzfLua files<cr>", { desc = "Find files" })
          vim.keymap.set("n", "<leader>/", "<cmd>FzfLua live_grep<cr>", { desc = "Search text" })
          vim.keymap.set("n", "<leader>b", "<cmd>FzfLua buffers<cr>", { desc = "Open buffers" })
          vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "File sidebar" })
          vim.keymap.set("n", "<leader>t", "<cmd>botright 15split | term<cr>i", { desc = "Terminal" })
          vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave terminal" })
        '';
      };

      # Lets micro's external clipboard reach the Wayland system clipboard.
      home.packages = [ pkgs.wl-clipboard ];
    };
}
