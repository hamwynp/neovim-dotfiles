local dap = require("dap")
local builtin = require("telescope.builtin")
local utils = require("config.utils")
local opts = { noremap = true, silent = true }

-- debugging keymaps
vim.keymap.set("n", "<leader>dt", dap.toggle_breakpoint, {})
vim.keymap.set("n", "<leader>dc", dap.continue, {})

-- LSP keymaps
vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

-- Diagnostic keymaps
vim.keymap.set("n", "<leader>dl", vim.diagnostic.open_float, opts)
vim.keymap.set("n", "<leader>dn", vim.diagnostic.goto_next, opts)
vim.keymap.set("n", "<leader>dp", vim.diagnostic.goto_prev, opts)
vim.keymap.set("n", "<leader>dd", vim.diagnostic.setqflist, opts)

-- Neo-tree keymaps
vim.keymap.set("n", "<leader>n", "<cmd>Neotree toggle<CR>", { noremap = true, silent = true })

-- none-ls keymaps
vim.keymap.set("n", "<C-S-n>", vim.lsp.buf.format, {})

-- telescope keymaps
vim.keymap.set("n", "<C-p>", builtin.find_files, {})
vim.keymap.set("n", "<leader>fg", builtin.live_grep, {})

-- Comment toggling
vim.keymap.set('n', '<C-/>', function()
  require('Comment.api').toggle.linewise.current()
end, { noremap = true, silent = true })
vim.keymap.set('x', '<C-/>', function()
  local esc = vim.api.nvim_replace_termcodes('<Esc>', true, false, true)
  vim.api.nvim_feedkeys(esc, 'nx', false)
  require('Comment.api').toggle.linewise(vim.fn.visualmode())
end, { noremap = true, silent = true })

-- nvim keymaps
vim.keymap.set("n", "<C-s>", ":w<CR>", { silent = true })
vim.keymap.set("n", "<A-q>", ":q!<CR>", { silent = true })
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR><Esc>')

-- bufferline keymaps
vim.keymap.set("n", "<A-w>", function()
  utils.smart_close_buffer()
end, { desc = "Smart close buffer" })

-- Linear buffer navigation (Firefox-style)
vim.keymap.set("n", "<Tab>", ":BufferLineCycleNext<CR>", { silent = true })
vim.keymap.set("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", { silent = true })

-- New/closed buffers
vim.keymap.set("n", "<C-t>", ":enew<CR>", { silent = true })
vim.keymap.set("n", "<S-t>", function()
  utils.reopen_last_closed()
end, { desc = "Reopen last closed buffer" })

-- Live server keymaps
vim.keymap.set("n", "<leader>ls", "<cmd>LiveServerStart<cr>", { desc = "Start live server", silent = true })
vim.keymap.set("n", "<leader>lq", "<cmd>LiveServerStop<cr>", { desc = "Stop live server", silent = true })
