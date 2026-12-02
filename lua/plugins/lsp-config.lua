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
        -- language servers (clangd comes from the system, rust-analyzer from rustup)
        "lua-language-server", "typescript-language-server", "texlab", "html-lsp", "css-lsp",
        "emmet-ls", "pyright", "ruff", "bash-language-server", "gopls", "marksman", "json-lsp",
        "rust_hdl", "jdtls",
        -- debuggers
        "debugpy", "bash-debug-adapter", "codelldb", "delve", "js-debug-adapter",
        "java-debug-adapter", "java-test",
        -- formatters and linters
        "stylua", "prettier", "shfmt", "shellcheck", "google-java-format", "checkstyle",
        "gofumpt", "goimports", "golangci-lint", "vhdl-style-guide",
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
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      })

      -- jdtls is started by nvim-jdtls, rust-analyzer by rustaceanvim (see languages.lua)
      vim.lsp.enable({
        "lua_ls", "ts_ls", "texlab", "html", "cssls", "emmet_ls", "pyright", "ruff",
        "bashls", "gopls", "marksman", "jsonls", "clangd", "vhdl_ls",
      })

      vim.diagnostic.config({
        virtual_text = { prefix = "●", spacing = 2 },
        signs = true,
        severity_sort = true,
        underline = true,
        float = { border = "rounded" },
      })
    end,
  },
}
