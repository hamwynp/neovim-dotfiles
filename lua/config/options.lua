local opt = vim.opt

-- indentation
opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2

-- display
opt.number = true
opt.relativenumber = true
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8

-- behaviour
opt.clipboard = "unnamedplus" -- share the system clipboard (wl-clipboard)
opt.undofile = true           -- undo history survives restarts
opt.ignorecase = true
opt.smartcase = true
opt.confirm = true
opt.mouse = "a"
opt.splitright = true
opt.splitbelow = true
opt.autoread = true

-- Python used by Neovim's own plugins (molten, jupytext), kept separate from project venvs
local data = vim.fn.stdpath("data")
local venv_python = data .. "/python-venv/bin/python"
if vim.fn.executable(venv_python) == 1 then
  vim.g.python3_host_prog = venv_python
end
-- small private bin dir (holds a jupytext symlink) without shadowing your own python
vim.env.PATH = vim.env.PATH .. ":" .. data .. "/bin"
