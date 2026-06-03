local utils = require("config.utils")
local opts = { noremap = true, silent = true }

-- debugging keymaps
vim.keymap.set("n", "<leader>dt", function()
  require("dap").toggle_breakpoint()
end, {})
vim.keymap.set("n", "<leader>dc", function()
  require("dap").continue()
end, {})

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
vim.keymap.set("n", "<C-p>", function()
  require("telescope.builtin").find_files()
end, {})
vim.keymap.set("n", "<leader>fg", function()
  require("telescope.builtin").live_grep()
end, {})

-- Comment toggling
-- Remap Ctrl+/ to Comment.nvim's built-in gc/gcc mappings so visual selections
-- use the plugin's native operator flow instead of a custom API wrapper.
vim.keymap.set("n", "<C-_>", "gcc", { remap = true, silent = true, desc = "Toggle comment" })
vim.keymap.set("x", "<C-_>", "gc", { remap = true, silent = true, desc = "Toggle comment" })

-- Keep the literal Ctrl+/ mapping as an alias for UIs that distinguish it.
vim.keymap.set("n", "<C-/>", "gcc", { remap = true, silent = true, desc = "Toggle comment" })
vim.keymap.set("x", "<C-/>", "gc", { remap = true, silent = true, desc = "Toggle comment" })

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
