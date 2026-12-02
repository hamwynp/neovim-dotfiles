return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "x" },
        desc = "Format",
      },
      {
        "<C-S-n>",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "x" },
        desc = "Format",
      },
      {
        "<leader>uf",
        function()
          vim.g.format_on_save = not vim.g.format_on_save
          vim.notify("Format on save: " .. (vim.g.format_on_save and "on" or "off"))
        end,
        desc = "Toggle format on save",
      },
    },
    opts = function()
      local prettier = { "prettier" }
      return {
        formatters_by_ft = {
          lua = { "stylua" },
          python = { "ruff_organize_imports", "ruff_format" },
          javascript = prettier,
          typescript = prettier,
          javascriptreact = prettier,
          typescriptreact = prettier,
          html = prettier,
          css = prettier,
          scss = prettier,
          json = prettier,
          jsonc = prettier,
          yaml = prettier,
          markdown = prettier,
          c = { "clang_format" },
          cpp = { "clang_format" },
          sh = { "shfmt" },
          bash = { "shfmt" },
          go = { "goimports", "gofumpt" },
          java = { "google-java-format" },
          rust = { "rustfmt" },
          vhdl = { "vsg" },
          tex = { "latexindent" },
        },
        formatters = {
          -- vsg rewrites a file in place, so run it on conform's temporary copy
          vsg = {
            command = "vsg",
            args = { "--fix", "-f", "$FILENAME" },
            stdin = false,
            exit_codes = { 0, 1 }, -- 1 = unfixable style violations remain
            timeout_ms = 10000,
          },
        },
        format_on_save = function()
          if vim.g.format_on_save then
            return { timeout_ms = 3000, lsp_format = "fallback" }
          end
        end,
      }
    end,
  },
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      -- shell is already linted by bashls (shellcheck) and python by ruff
      local lint = require("lint")
      lint.linters_by_ft = { go = { "golangcilint" } }
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
        group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
        callback = function(args)
          if vim.bo[args.buf].filetype == "go" and not vim.fs.root(args.buf, "go.mod") then
            return
          end
          lint.try_lint()
          -- checkstyle only for projects that ship their own rules
          if vim.bo[args.buf].filetype == "java" then
            local root = vim.fs.root(args.buf, "checkstyle.xml")
            if root then
              lint.linters.checkstyle.config_file = root .. "/checkstyle.xml"
              lint.try_lint("checkstyle")
            end
          end
        end,
      })
    end,
  },
}
