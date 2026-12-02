return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    local languages = {
      "html", "css", "javascript", "typescript", "tsx", "json", "lua", "vim", "vimdoc",
      "bash", "python", "go", "gomod", "java", "c", "cpp", "rust", "vhdl", "make", "cmake",
      "sql", "dockerfile", "markdown", "markdown_inline", "yaml", "toml", "regex",
      "comment", "diff", "gitcommit",
    }
    ts.setup({})
    local installed = ts.get_installed("parsers")
    local missing = vim.tbl_filter(function(lang)
      return not vim.list_contains(installed, lang)
    end, languages)
    if #missing > 0 then
      ts.install(missing)
    end

    -- Start highlighting for any filetype that has a parser (sh, tsx, ... included).
    -- LaTeX is left to vimtex.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
      callback = function(args)
        if args.match ~= "tex" and args.match ~= "plaintex" then
          pcall(vim.treesitter.start, args.buf)
        end
      end,
    })
  end,
}
