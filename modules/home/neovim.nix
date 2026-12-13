# Neovim configuré avec nvf (module fourni par modules/nixos/home-manager.nix).
# Exemple de référence : https://github.com/NotAShelf/nvf/blob/main/configuration.nix
{
  # Variable pour le plugin avante (désactivé) : à retirer (commit suivant).
  home.sessionVariables = {
    AVANTE_GEMINI_API_KEY = "";
  };

  programs.nvf = {
    enable = true;
    defaultEditor = true;
    settings.vim = {
      theme = {
        enable = true;
        name = "tokyonight";
        style = "night";
        transparent = true;
      };

      clipboard = {
        enable = true;
        registers = "unnamedplus";
      };

      lsp = {
        enable = true;
        formatOnSave = true;
        trouble.enable = true;
        lspSignature.enable = true;
        lightbulb.enable = true;
      };

      languages = {
        enableFormat = true;
        enableTreesitter = true;
        enableExtraDiagnostics = true;

        nix = {
          enable = true;
          format.enable = true;
          lsp.enable = true;
          treesitter.enable = true;
        };

        elixir = {
          enable = true;
          elixir-tools.enable = true;
          format.enable = true;
          lsp.enable = true;
          lsp.servers = [ "elixir-ls" ];
          treesitter.enable = true;
        };

        markdown = {
          enable = true;
          format.enable = true;
          lsp.enable = true;
        };
      };

      visuals = {
        nvim-web-devicons.enable = true;
        nvim-cursorline.enable = true;
      };

      ui.noice.enable = true;

      autopairs.nvim-autopairs.enable = true;

      binds = {
        whichKey.enable = true;
        cheatsheet.enable = true;
      };

      telescope.enable = true;
      treesitter.enable = true;
      statusline.lualine.enable = true;
      utility.motion.leap.enable = true;
      autocomplete.nvim-cmp.enable = true;
    };
  };
}
