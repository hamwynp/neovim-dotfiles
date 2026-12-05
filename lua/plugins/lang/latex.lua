return {
  "lervag/vimtex",
  lazy = false, -- vimtex lazy-loads itself
  init = function()
    vim.g.vimtex_compiler_method = "latexmk"
    -- zathura_simple works on Wayland (no xdotool needed)
    vim.g.vimtex_view_method = "zathura_simple"
    vim.g.vimtex_quickfix_mode = 0
    vim.g.tex_flavor = "latex"
    vim.g.vimtex_view_automatic = 1
    vim.g.vimtex_compiler_latexmk = {
      options = { "-synctex=1", "-interaction=nonstopmode" },
      continuous = 1,
    }
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user_vimtex", { clear = true }),
      pattern = { "tex", "plaintex" },
      callback = function(args)
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
        end
        map("<leader>lc", "<cmd>VimtexCompile<CR>", "LaTeX compile")
        map("<leader>lv", "<cmd>VimtexView<CR>", "LaTeX view")
        map("<leader>le", "<cmd>VimtexErrors<CR>", "LaTeX errors")
        map("<leader>lt", "<cmd>VimtexTocToggle<CR>", "LaTeX contents")
      end,
    })
  end,
}
