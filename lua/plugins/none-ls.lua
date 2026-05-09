return {
  "nvimtools/none-ls.nvim",
  dependencies = {
    "williamboman/mason.nvim",
    "jay-babu/mason-null-ls.nvim",
  },
  config = function()
    local null_ls = require("null-ls")   
    local mason_null_ls = require("mason-null-ls")

    mason_null_ls.setup({
      automatic_installation = true,
      handlers = {},
    })

    null_ls.setup({
      sources = {
        -- Lua
        null_ls.builtins.formatting.stylua,

        -- JS / HTML / CSS
        null_ls.builtins.formatting.prettier,

        -- Python
        null_ls.builtins.formatting.black,

        -- C / C++
        null_ls.builtins.formatting.clang_format,

        -- Bash / Shell
        null_ls.builtins.formatting.shfmt,
      },
    })
  end,
}

