{
  homeManager.base =
    { pkgs, ... }:
    {
      programs.zed-editor = {
        enable = true;
        extensions = [ "dracula" ];
        userSettings.theme = "Dracula";
      };

      programs.micro = {
        enable = true;
        settings = {
          colorscheme = "dracula-tc";
          diffgutter = true;
        };
      };

      programs.neovim = {
        enable = true;
        defaultEditor = true;
        plugins = with pkgs.vimPlugins; [
          dracula-nvim
          nvim-treesitter.withAllGrammars
          nvim-lspconfig
          blink-cmp
          fzf-lua
          gitsigns-nvim
          which-key-nvim
        ];
        extraPackages = [ pkgs.nixd ];
        initLua = ''
          vim.g.mapleader = " "
          vim.cmd.colorscheme("dracula")

          -- pcall: filetypes without a grammar keep the regular highlighting.
          vim.api.nvim_create_autocmd("FileType", {
            callback = function() pcall(vim.treesitter.start) end,
          })

          require("blink.cmp").setup({})
          vim.lsp.enable("nixd")

          vim.keymap.set("n", "<leader>f", "<cmd>FzfLua files<cr>", { desc = "Find files" })
          vim.keymap.set("n", "<leader>/", "<cmd>FzfLua live_grep<cr>", { desc = "Search text" })
          vim.keymap.set("n", "<leader>b", "<cmd>FzfLua buffers<cr>", { desc = "Open buffers" })
        '';
      };

      # Lets micro's external clipboard reach the Wayland system clipboard.
      home.packages = [ pkgs.wl-clipboard ];
    };
}
