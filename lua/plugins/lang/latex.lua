-- Start (or stop) compiling. Without a "% !TeX program = ..." line, ask which engine to use.
local function compile()
  if not vim.b.vimtex then return vim.cmd("VimtexCompile") end
  local running = vim.fn.eval("b:vimtex.compiler.is_running()") == 1
  if running or vim.fn.eval("b:vimtex.get_tex_program()") ~= "_" then return vim.cmd("VimtexCompile") end

  local buf = vim.api.nvim_get_current_buf()
  -- open on the list (not the search box) so j/k move right away
  local opts = { prompt = "Compile with", snacks = { focus = "list" } }
  vim.ui.select({ "xelatex", "pdflatex", "lualatex" }, opts, function(choice)
    if not choice or not vim.api.nvim_buf_is_valid(buf) then return end
    -- "_" is the engine vimtex uses when the file doesn't name one
    local engines = vim.g.vimtex_compiler_latexmk_engines
    engines._ = ({ xelatex = "-xelatex", pdflatex = "-pdf", lualatex = "-lualatex" })[choice]
    vim.g.vimtex_compiler_latexmk_engines = engines
    vim.api.nvim_buf_call(buf, function() vim.cmd("VimtexCompile") end)
  end)
end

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
    vim.api.nvim_create_user_command("TexCompile", compile, { desc = "Compile LaTeX, asking for the engine" })
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user_vimtex", { clear = true }),
      pattern = { "tex", "plaintex" },
      callback = function(args)
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
        end
        map("<leader>lc", compile, "LaTeX compile")
        map("<leader>lv", "<cmd>VimtexView<CR>", "LaTeX view")
        map("<leader>le", "<cmd>VimtexErrors<CR>", "LaTeX errors")
        map("<leader>lt", "<cmd>VimtexTocToggle<CR>", "LaTeX contents")
      end,
    })
  end,
}
