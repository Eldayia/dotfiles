return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,

    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = true,
        term_colors = true,
        styles = {
          comments = { "italic" },
          keywords = { "italic" },
          functions = { "bold" },
        },
        lsp_styles = {
          underlines = {
            errors = { "undercurl" },
            hints = { "undercurl" },
            warnings = { "undercurl" },
            information = { "undercurl" },
          },
        },

        integrations = {
          treesitter = true,
          native_lsp = {
            enabled = true,
            underlines = {
              errors = { "undercurl" },
              hints = { "undercurl" },
              warnings = { "undercurl" },
              information = { "undercurl" },
            },
          },
          blink_cmp = { style = "bordered" },
          telescope = { enabled = true },
          neotree = true,
          gitsigns = true,
          which_key = true,
          mason = true,
          noice = true,
          notify = true,
          snacks = { enabled = true },
          dropbar = { enabled = true, color_mode = true },
          lsp_trouble = true,
          dap = true,
          dap_ui = true,
          overseer = true,
          neotest = true,
          rainbow_delimiters = true,
          indent_blankline = { enabled = false },
        },

        custom_highlights = function(c)
          return {
            -- Fenêtres flottantes lisibles malgré la transparence.
            NormalFloat = { bg = c.mantle },
            FloatBorder = { fg = c.blue, bg = c.mantle },
            FloatTitle = { fg = c.mantle, bg = c.blue, style = { "bold" } },
            BlinkCmpMenu = { bg = c.mantle },
            BlinkCmpMenuBorder = { fg = c.blue, bg = c.mantle },
            BlinkCmpMenuSelection = { fg = c.base, bg = c.green, style = { "bold" } },
            BlinkCmpDoc = { bg = c.mantle },
            BlinkCmpDocBorder = { fg = c.blue, bg = c.mantle },
            BlinkCmpSignatureHelp = { bg = c.mantle },
            BlinkCmpSignatureHelpBorder = { fg = c.blue, bg = c.mantle },
            BlinkCmpGhostText = { fg = c.overlay1, style = { "italic" } },
            CursorLineNr = { fg = c.peach, style = { "bold" } },
            WinSeparator = { fg = c.surface1 },
            NeoTreeWinSeparator = { fg = c.surface1 },
            ColorColumn = { bg = c.surface0 },
          }
        end,
      })

      vim.cmd.colorscheme("catppuccin")
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      local function lsp_clients()
        local names = {}
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
          table.insert(names, client.name)
        end
        return #names > 0 and ("  " .. table.concat(names, ", ")) or ""
      end

      return {
        options = {
          theme = "catppuccin",
          globalstatus = true,
          component_separators = "",
          section_separators = { left = "", right = "" },
          disabled_filetypes = { statusline = { "snacks_dashboard" } },
        },
        sections = {
          lualine_a = { { "mode", icon = "", separator = { left = "" }, right_padding = 2 } },
          lualine_b = {
            { "branch", icon = "" },
            { "diff", symbols = { added = " ", modified = " ", removed = " " } },
          },
          lualine_c = {
            {
              "diagnostics",
              symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
            },
            { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
            { "filename", path = 1, symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" } },
          },
          lualine_x = {
            {
              function() return require("noice").api.status.mode.get() end,
              cond = function()
                return package.loaded["noice"] and require("noice").api.status.mode.has()
              end,
              color = { fg = "#fab387" },
            },
            { lsp_clients, color = { fg = "#89b4fa" } },
            "encoding",
            { "fileformat", symbols = { unix = "", dos = "", mac = "" } },
          },
          lualine_y = { "progress" },
          lualine_z = { { "location", separator = { right = "" }, left_padding = 2 } },
        },
        extensions = { "neo-tree", "lazy", "toggleterm", "trouble", "mason", "nvim-dap-ui", "quickfix" },
      }
    end,
  },

  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      local ok, cat = pcall(function() return require("catppuccin.special.bufferline").get_theme() end)
      return {
      highlights = ok and cat() or nil,
      options = {
        mode = "buffers",
        themable = true,
        separator_style = "thin",
        always_show_bufferline = true,
        show_buffer_close_icons = true,
        show_close_icon = false,
        color_icons = true,
        indicator = { style = "underline" },
        hover = { enabled = true, delay = 150, reveal = { "close" } },
        close_command = function(n) require("mini.bufremove").delete(n, false) end,
        right_mouse_command = function(n) require("mini.bufremove").delete(n, false) end,
        diagnostics = "nvim_lsp",
        diagnostics_indicator = function(_, _, diag)
          local icons = { error = " ", warning = " " }
          local out = {}
          for _, sev in ipairs({ "error", "warning" }) do
            if diag[sev] then table.insert(out, icons[sev] .. diag[sev]) end
          end
          return table.concat(out, " ")
        end,
        offsets = {
          {
            filetype = "neo-tree",
            text = "󰙅  Explorer",
            text_align = "center",
            separator = true,
            highlight = "Directory",
          },
        },
      },
      }
    end,
    keys = {
      { "<S-l>", "<cmd>BufferLineCycleNext<CR>", desc = "Buffer: next" },
      { "<S-h>", "<cmd>BufferLineCyclePrev<CR>", desc = "Buffer: previous" },
    },
  },

  {
    "nvim-mini/mini.bufremove",
    version = false,
    opts = {},
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",

      -- Affiche l'aide après 3 secondes d'attente sur un préfixe.
      delay = 300,

      -- Which-Key connaît aussi les grandes familles de raccourcis natifs.
      plugins = {
        marks = true,
        registers = true,
        spelling = {
          enabled = true,
          suggestions = 20,
        },
        presets = {
          operators = true,
          motions = true,
          text_objects = true,
          windows = true,
          nav = true,
          z = true,
          g = true,
        },
      },

      -- Organisation du menu principal Space.
      spec = {
        { "<leader>b", group = "Buffers" },
        { "<leader>f", group = "Find / Search" },
        { "<leader>g", group = "Git" },
        { "<leader>l", group = "LSP" },
        { "<leader>s", group = "Symbols" },
        { "<leader>t", group = "Toggle / Terminal" },
        { "<leader>w", group = "Windows" },
        { "<leader>x", group = "Diagnostics" },

        { "<leader>c", desc = "42: compile current C file" },
        { "<leader>r", desc = "42: run compiled program" },
        { "<leader>n", desc = "42: Norminette project" },

        { "g", group = "Go / LSP / native" },
        { "z", group = "Fold / spelling / native" },
        { "]", group = "Next" },
        { "[", group = "Previous" },
        { "<C-w>", group = "Native windows" },
      },
    },

    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = true })
        end,
        desc = "Show all available keymaps",
      },
    },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Diagnostics" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer diagnostics" },
    },
    opts = {},
  },

  ---------------------------------------------------------------------------
  -- Cmdline en popup, messages et progression LSP jolis
  ---------------------------------------------------------------------------
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      cmdline = { view = "cmdline_popup" },
      lsp = {
        -- blink.cmp gère déjà la signature et la doc de complétion.
        signature = { enabled = false },
        hover = { enabled = true },
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
      routes = {
        -- Évite le spam "written" à chaque :w
        { filter = { event = "msg_show", kind = "", find = "written" }, opts = { skip = true } },
      },
    },
  },

  ---------------------------------------------------------------------------
  -- Breadcrumbs façon VSCode (fichier > fonction > ...)
  ---------------------------------------------------------------------------
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  ---------------------------------------------------------------------------
  -- Couleurs (#hex, rgb(), ...) affichées directement dans le code
  ---------------------------------------------------------------------------
  {
    "brenoprata10/nvim-highlight-colors",
    event = { "BufReadPost", "BufNewFile" },
    opts = { render = "virtual", virtual_symbol = "■", enable_tailwind = true },
  },

  ---------------------------------------------------------------------------
  -- Parenthèses colorées par niveau
  ---------------------------------------------------------------------------
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
  },

  ---------------------------------------------------------------------------
  -- TODO / FIXME / NOTE surlignés
  ---------------------------------------------------------------------------
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "<leader>ft", "<cmd>TodoTelescope<CR>", desc = "Find TODOs" },
    },
  },

  ---------------------------------------------------------------------------
  -- Contexte collant (fonction courante en haut de l'écran)
  ---------------------------------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { max_lines = 3, multiline_threshold = 1 },
  },
}
