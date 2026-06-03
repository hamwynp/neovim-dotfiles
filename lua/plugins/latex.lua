-- latex.lua
return {
  {
    "lervag/vimtex",
    ft = { "tex", "plaintex" },
    lazy = false,
    init = function()
      -- Compiler & viewer
      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_view_method = "zathura"
      vim.g.vimtex_quickfix_mode = 0
      vim.g.tex_flavor = "latex"

      -- Global latexmk options with continuous compilation
      vim.g.vimtex_compiler_latexmk = {
        options = {
          "-synctex=1",
          "-interaction=nonstopmode",
        },
        continuous = 1,       -- keep latexmk running; recompile on save
      }

      -- Auto‑open the viewer after a successful compile
      vim.g.vimtex_view_automatic = 1

      -- Key mappings (keep yours if you like, or use these)
      vim.keymap.set("n", "<leader>lc", ":VimtexCompile<CR>", { silent = true })
      vim.keymap.set("n", "<leader>lv", ":VimtexView<CR>", { silent = true })
      vim.keymap.set("n", "<leader>le", ":VimtexErrors<CR>", { silent = true })
      vim.keymap.set("n", "<leader>lt", ":VimtexTocToggle<CR>", { silent = true })
    end,
  },
}
