return {
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall", "MasonLog" },
    opts = {
      ui = {
        border = "rounded",
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      { "mason-org/mason-lspconfig.nvim" },
      { "saghen/blink.cmp" },
    },
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Capacités d'autocomplétion pour TOUS les serveurs.
      vim.lsp.config("*", { capabilities = capabilities })

      vim.lsp.config("clangd", {
        capabilities = capabilities,
        before_init = function(params)
          -- Use the standard LSP position encodings with clangd.
          params.capabilities.offsetEncoding = nil
        end,
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
          "--completion-style=detailed",
          "--function-arg-placeholders=1",
          "--header-insertion=iwyu",
        },
        filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
        root_markers = {
          ".clangd",
          ".clang-tidy",
          ".clang-format",
          "compile_commands.json",
          "compile_flags.txt",
          "Makefile",
          ".git",
        },
      })

      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = {
              checkThirdParty = false,
              library = { vim.env.VIMRUNTIME },
            },
            telemetry = { enable = false },
          },
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "clangd",
          "lua_ls",
          "pyright",
          "bashls",
          "jsonls",
          "html",
          "cssls",
          "ts_ls",
          "marksman",
        },
        automatic_enable = true,
      })

      vim.diagnostic.config({
        virtual_text = { spacing = 4, prefix = "●" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = " ",
            [vim.diagnostic.severity.HINT] = "󰌵 ",
          },
        },
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = true },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local bufnr = args.buf
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, {
              buffer = bufnr,
              silent = true,
              desc = desc,
            })
          end

          map("n", "K", vim.lsp.buf.hover, "LSP documentation")
          map("n", "gd", vim.lsp.buf.definition, "Go to definition")
          map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
          map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
          map("n", "gT", vim.lsp.buf.type_definition, "Go to type definition")
          map("n", "gr", function() require("telescope.builtin").lsp_references() end, "Find references")
          map("n", "<leader>ss", function() require("telescope.builtin").lsp_document_symbols() end, "Document symbols")
          map("n", "<leader>sS", function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end, "Workspace symbols")
          map("n", "<leader>lr", vim.lsp.buf.rename, "Rename symbol")
          map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, "Code action")
          map("n", "<leader>ld", vim.diagnostic.open_float, "Show diagnostic")
          map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
          map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
          map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")

          -- Inlay hints (types/paramètres en ligne, comme VSCode).
          map("n", "<leader>th", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
          end, "Toggle inlay hints")
        end,
      })
    end,
  },

  {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = { "rafamadriz/friendly-snippets" },

    opts = function()
      -------------------------------------------------------------------------
      -- Entrée n'accepte une proposition QUE si tu as navigué dedans
      -- (Ctrl+n / Ctrl+p / flèches). Sinon Entrée = nouvelle ligne.
      -------------------------------------------------------------------------
      local navigated = false
      local group = vim.api.nvim_create_augroup("BlinkExplicitSelect", { clear = true })
      vim.api.nvim_create_autocmd({ "TextChangedI", "InsertLeave" }, {
        group = group,
        callback = function() navigated = false end,
      })

      local function nav(direction)
        return function(cmp)
          local ok = direction > 0 and cmp.select_next() or cmp.select_prev()
          if ok then navigated = true end
          return ok
        end
      end

      -------------------------------------------------------------------------
      -- Tab façon VSCode :
      --   menu ouvert  -> accepte la proposition (la 1re par défaut)
      --   snippet actif -> champ suivant
      --   sinon        -> vraie tabulation (norme 42 OK)
      -- Si le mot tapé est déjà exactement la proposition (ex: "int"),
      -- Tab ferme le menu et insère une tabulation (alignement 42).
      -------------------------------------------------------------------------
      local function smart_tab(cmp)
        if not cmp.is_menu_visible() then return end
        local item = cmp.get_selected_item() or (cmp.get_items() or {})[1]
        if not item then return end

        local col = vim.api.nvim_win_get_cursor(0)[2]
        local word = vim.api.nvim_get_current_line():sub(1, col):match("[%w_]*$") or ""
        local label = vim.trim(item.filterText or item.label or "")
        if word ~= "" and label == word then
          cmp.hide()
          return false
        end
        return cmp.select_and_accept()
      end

      return {
        keymap = {
          preset = "none",

          ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
          ["<C-e>"] = { "hide", "fallback" },

          ["<Tab>"] = { smart_tab, "snippet_forward", "fallback" },
          ["<S-Tab>"] = { "snippet_backward", "fallback" },

          ["<C-n>"] = { nav(1), "fallback" },
          ["<C-p>"] = { nav(-1), "fallback" },
          ["<Down>"] = { nav(1), "fallback" },
          ["<Up>"] = { nav(-1), "fallback" },

          ["<CR>"] = {
            function(cmp)
              if navigated and cmp.is_menu_visible() then return cmp.accept() end
            end,
            "fallback",
          },
          ["<C-y>"] = { "select_and_accept", "fallback" },

          ["<C-b>"] = { "scroll_documentation_up", "fallback" },
          ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        },

        appearance = {
          nerd_font_variant = "mono",
        },

        completion = {
          trigger = {
            show_on_keyword = true,
            show_on_trigger_character = true,
          },

          list = {
            selection = {
              preselect = true, -- 1re proposition surlignée, comme VSCode
              auto_insert = false,
            },
          },

          accept = {
            auto_brackets = { enabled = true },
          },

          menu = {
            auto_show = true,
            border = "rounded",
            scrollbar = false,
            winhighlight = "Normal:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder,CursorLine:BlinkCmpMenuSelection,Search:None",
            draw = {
              treesitter = { "lsp" },
              columns = {
                { "kind_icon" },
                { "label", "label_description", gap = 1 },
                { "kind", "source_name", gap = 1 },
              },
              components = {
                source_name = {
                  text = function(ctx) return "[" .. ctx.source_name .. "]" end,
                  highlight = "Comment",
                },
              },
            },
          },

          documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
            window = { border = "rounded" },
          },

          ghost_text = {
            enabled = true,
          },
        },

        signature = {
          enabled = true,
          window = { border = "rounded" },
        },

        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },

        cmdline = {
          keymap = { preset = "cmdline" },
          completion = { menu = { auto_show = true } },
        },

        fuzzy = {
          implementation = "prefer_rust_with_warning",
        },
      }
    end,

    opts_extend = {
      "sources.default",
    },
  },
}
