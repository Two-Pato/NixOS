{ config, ... }:
{
  flake.homeModules.nixos-base = {
    programs.nvf = {
      enable = true;

      settings.vim = {
        viAlias = false;
        vimAlias = true;
        preventJunkFiles = true;

        clipboard = {
          enable = true;
          registers = "unnamedplus";
        };

        # Options
        options = {
          cursorline = true;
          showmode = false;
          undofile = true;

          # Tabs
          autoindent = true;
          expandtab = true;
          shiftwidth = 2;
          tabstop = 2;
        };

        # Gui
        theme = {
          enable = true;
          default = "github";

          themes.github = {
            enable = true;
            setupOpts = {
              style = "light";
              transparent = true;
            };
          };
        };

        visuals = {
          nvim-web-devicons.enable = true;
        };

        statusline.lualine = {
          enable = true;
          setupOpts.options.globalstatus = true;
        };

        notify.nvim-notify = {
          enable = true;
          setupOpts.background_colour = "#${config.colors.base07-hex}";
        };

        ui = {
          noice.enable = true;
        };

        # Plugins
        filetree.nvimTree = {
          enable = true;
          openOnSetup = true;
        };

        telescope.enable = true;

        binds = {
          cheatsheet.enable = true;
          whichKey.enable = true;
        };

        utility.images.image-nvim = {
          enable = true;
          setupOpts.backend = "kitty";
        };

        # Keymaps
        globals.mapleader = " ";

        keymaps = [
          # Filetree
          {
            key = "<leader>ec";
            mode = "n";
            silent = true;
            action = "<cmd>NvimTreeCollapse<CR>";
            desc = "Collapse file explorer";
          }
          {
            key = "<leader>ee";
            mode = "n";
            silent = true;
            action = "<cmd>NvimTreeToggle<CR>";
            desc = "Toggle file explorer";
          }
          {
            key = "<leader>ef";
            mode = "n";
            silent = true;
            action = "<cmd>NvimTreeFindFileToggle<CR>";
            desc = "Toggle file explorer on current file";
          }
          {
            key = "<leader>er";
            mode = "n";
            silent = true;
            action = "<cmd>NvimTreeRefresh<CR>";
            desc = "Refresh file explorer";
          }

          # Clipboard
          {
            key = "<leader>p";
            mode = "n";
            silent = true;
            action = "o<Esc>p";
            desc = "Paste clipboard in new line below";
          }
        ];

        autocmds = [
          {
            event = [ "BufReadCmd" ];
            pattern = [ "*.cbz" ];
            command = "call zip#Browse(expand('<amatch>'))";
          }
        ];
      };
    };
  };
}
