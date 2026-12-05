return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    local languages = {
      "html",
      "css",
      "javascript",
      "typescript",
      "tsx",
      "json",
      "lua",
      "vim",
      "vimdoc",
      "bash",
      "python",
      "java",
      "c",
      "cpp",
      "vhdl",
      "make",
      "cmake",
      "sql",
      "dockerfile",
      "markdown",
      "markdown_inline",
      "yaml",
      "toml",
      "regex",
      "comment",
      "diff",
      "gitcommit",
      "git_rebase",
      "gitignore",
      "query",
      "luadoc",
      "jsdoc",
      "scss",
      "xml",
      "ini",
      "csv",
      "printf",
      "latex",
    }
    ts.setup({})
    local installed = ts.get_installed("parsers")
    local missing = vim.tbl_filter(function(lang) return not vim.list_contains(installed, lang) end, languages)
    if #missing > 0 then ts.install(missing) end

    -- Start highlighting for any filetype that has a parser (sh, tsx, ... included).
    -- LaTeX is left to vimtex.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
      callback = function(args)
        if args.match == "tex" or args.match == "plaintex" then return end
        if pcall(vim.treesitter.start, args.buf) then
          -- folds follow the syntax tree (za toggle, zc close, zR open all)
          local win = vim.fn.bufwinid(args.buf)
          if win ~= -1 then
            vim.wo[win][0].foldmethod = "expr"
            vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
        end
      end,
    })
  end,
}
