return {
  {
    "williamboman/mason.nvim",
    lazy = false,
    priority = 900,
    opts = {},
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    lazy = false,
    opts = {
      ensure_installed = {
        -- language servers (clangd comes from the system)
        "lua-language-server",
        "typescript-language-server",
        "texlab",
        "html-lsp",
        "css-lsp",
        "emmet-ls",
        "pyright",
        "ruff",
        "bash-language-server",
        "marksman",
        "json-lsp",
        "rust_hdl",
        "jdtls",
        -- debuggers
        "debugpy",
        "bash-debug-adapter",
        "codelldb",
        "js-debug-adapter",
        "java-debug-adapter",
        "java-test",
        -- formatters and linters
        "stylua",
        "prettier",
        "shfmt",
        "shellcheck",
        "google-java-format",
        "checkstyle",
        "vhdl-style-guide",
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = { "williamboman/mason.nvim", "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } } } },
      })

      -- vimtex handles compilation
      vim.lsp.config("texlab", {
        settings = { texlab = { build = { onSave = false }, chktex = { onOpenAndSave = true } } },
      })

      vim.lsp.config("emmet_ls", {
        filetypes = { "html", "css", "javascriptreact", "typescriptreact" },
        init_options = { html = { options = { ["bem.enabled"] = true } } },
      })

      -- pyright does types, ruff does linting; let pyright own hover
      vim.lsp.config("ruff", {
        on_attach = function(client) client.server_capabilities.hoverProvider = false end,
      })

      -- jdtls is started by nvim-jdtls (see languages.lua)
      vim.lsp.enable({
        "lua_ls",
        "ts_ls",
        "texlab",
        "html",
        "cssls",
        "emmet_ls",
        "pyright",
        "ruff",
        "bashls",
        "marksman",
        "jsonls",
        "clangd",
        "vhdl_ls",
      })

      vim.diagnostic.config({
        virtual_text = { prefix = "●", spacing = 2 },
        virtual_lines = false, -- <leader>uv toggles full multi-line messages
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = " ",
            [vim.diagnostic.severity.HINT] = "󰌵 ",
          },
        },
        severity_sort = true,
        underline = true,
        update_in_insert = false,
        float = { border = "rounded", source = "if_many" },
      })
    end,
  },
}
