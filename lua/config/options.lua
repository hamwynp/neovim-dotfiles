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
opt.sidescrolloff = 8
opt.laststatus = 3 -- one statusline for all splits
opt.cmdheight = 0 -- no empty command row; noice floats the : line, lualine shows macros
opt.showcmdloc = "statusline" -- pending keys go to lualine (%S)
opt.ruler = false
opt.winborder = "rounded" -- every floating window gets rounded corners
opt.showmode = false -- lualine already shows the mode
opt.pumheight = 12 -- completion menu height
opt.splitkeep = "screen" -- text doesn't jump when splits open/close
opt.smoothscroll = true -- scroll wrapped lines by screen line
opt.breakindent = true -- wrapped lines keep their indent
opt.linebreak = true -- wrap at word boundaries
opt.wrap = false
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.fillchars = { eob = " ", diff = "╱", fold = " ", foldopen = "", foldclose = "", foldsep = " " }

-- folds: treesitter-based (set per buffer in treesitter.lua), all open by default
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldtext = "" -- show the folded line with its own highlighting

-- editing
opt.inccommand = "split" -- live preview of :s substitutions
opt.virtualedit = "block" -- visual-block can go past line ends
opt.jumpoptions = "view" -- jumping back restores the scroll position
opt.updatetime = 250 -- faster CursorHold (diagnostic floats, word highlight)
opt.timeoutlen = 400 -- which-key pops up sooner
opt.shortmess:append({ I = true, c = true }) -- no intro screen, no completion chatter

-- behaviour
opt.clipboard = "unnamedplus" -- share the system clipboard (wl-clipboard)
opt.undofile = true -- undo history survives restarts
opt.ignorecase = true
opt.smartcase = true
opt.confirm = true
opt.mouse = "a"
opt.splitright = true
opt.splitbelow = true
opt.autoread = true
opt.spelllang = { "en_us" }

-- Python used by Neovim's own plugins (molten, jupytext), kept separate from project venvs
local data = vim.fn.stdpath("data")
local venv_python = data .. "/python-venv/bin/python"
if vim.fn.executable(venv_python) == 1 then vim.g.python3_host_prog = venv_python end
-- small private bin dir (holds a jupytext symlink) without shadowing your own python
vim.env.PATH = vim.env.PATH .. ":" .. data .. "/bin"
