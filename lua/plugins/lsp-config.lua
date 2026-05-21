return {
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "ts_ls",
          "texlab",
          "html",        -- ← NEW
          "cssls",       -- ← NEW
          "emmet_ls",    -- ← NEW
        },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- Existing Lua, TS, LaTeX...

      -- 🧩 HTML
      vim.lsp.config["html"] = {
        capabilities = capabilities,
      }
      vim.lsp.enable("html")

      -- 🧩 CSS
      vim.lsp.config["cssls"] = {
        capabilities = capabilities,
      }
      vim.lsp.enable("cssls")

      -- 🧩 Emmet (with custom expand key to avoid conflict with C-e)
      vim.lsp.config["emmet_ls"] = {
        capabilities = capabilities,
        filetypes = { "html", "css", "javascriptreact", "typescriptreact" },
        init_options = { html = { options = { ["bem.enabled"] = true } } },
        on_attach = function(client, bufnr)
          -- use <C-y>, to expand (default in many Emmet plugins)
          vim.keymap.set({ "n", "i" }, "<C-y>,", function()
            vim.lsp.buf.execute_command({ command = "emmet.expandAbbreviation" })
          end, { buffer = bufnr, desc = "Emmet expand" })
        end,
      }
      vim.lsp.enable("emmet_ls")

      -- ... rest (diagnostics, etc.)
    end,
  },
}
