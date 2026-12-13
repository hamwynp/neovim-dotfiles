-- Leaders must be set before plugins load
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
vim.cmd.colorscheme("poimandres-darker")

require("config.lazy")

require("config.keymaps")
require("config.autocmds")
require("config.bidi").setup()
