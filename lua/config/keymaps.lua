local utils = require("config.utils")
local map = function(mode, lhs, rhs, desc, extra)
  vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { silent = true, desc = desc }, extra or {}))
end

-- LSP
map("n", "K", function() vim.lsp.buf.hover({ border = "rounded" }) end, "Hover")
-- built in since 0.11: grn rename, gra code action, grr references, gri implementation,
-- grt type definition, gO document symbols
map("n", "gd", vim.lsp.buf.definition, "Go to definition")
map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")

-- Diagnostics
map("n", "<leader>dl", vim.diagnostic.open_float, "Line diagnostics")
map("n", "<leader>dn", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
map("n", "<leader>dp", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
map("n", "<leader>dd", vim.diagnostic.setqflist, "Diagnostics to quickfix")

-- Files
map("n", "<C-s>", function() utils.save() end, "Save")
map("i", "<C-s>", function()
  vim.cmd.stopinsert()
  utils.save()
end, "Save")
map("n", "<A-q>", "<cmd>quit!<CR>", "Force quit window")
map("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>", "Clear search highlight")

-- Comments (built-in gc, with ts-comments)
for _, lhs in ipairs({ "<C-_>", "<C-/>" }) do
  map("n", lhs, "gcc", "Toggle comment", { remap = true })
  map("x", lhs, "gc", "Toggle comment", { remap = true })
end

-- Buffers
map("n", "<A-w>", function() utils.close_buffer() end, "Close buffer")
map("n", "<C-i>", "<C-i>", "Jump forward") -- keep Ctrl+I separate from Tab
map("n", "<C-t>", "<cmd>enew<CR>", "New buffer")
map("n", "<A-t>", utils.reopen_last_closed, "Reopen closed buffer")

-- Windows and terminal
map("n", "<C-h>", "<C-w>h", "Window left")
map("n", "<C-j>", "<C-w>j", "Window down")
map("n", "<C-k>", "<C-w>k", "Window up")
map("n", "<C-l>", "<C-w>l", "Window right")
map("t", "<Esc><Esc>", [[<C-\><C-n>]], "Leave terminal mode")

map("n", "<C-Up>", "<cmd>resize +2<CR>", "Taller window")
map("n", "<C-Down>", "<cmd>resize -2<CR>", "Shorter window")
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", "Narrower window")
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", "Wider window")
map("n", "<leader>-", "<C-w>s", "Split below")
map("n", "<leader>|", "<C-w>v", "Split right")
map("n", "<leader>wd", "<C-w>c", "Close window")
map("n", "<leader>wo", "<C-w>o", "Close other windows")
map("n", "<leader>w=", "<C-w>=", "Equalize windows")

-- More buffers (bufferline-specific ones live in plugins/ui/bufferline.lua)
map("n", "<leader>bd", function() utils.close_buffer() end, "Close buffer")

-- Editing
-- j / k move by screen line on wrapped text (counts like 5j still use real lines)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", "Down", { expr = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Up", { expr = true })
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<CR>==", "Move line down")
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<CR>==", "Move line up")
map("i", "<A-j>", "<Esc><cmd>move .+1<CR>==gi", "Move line down")
map("i", "<A-k>", "<Esc><cmd>move .-2<CR>==gi", "Move line up")
map("x", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<CR>gv=gv", "Move selection down")
map("x", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<CR>gv=gv", "Move selection up")
map("x", "<", "<gv", "Indent left")
map("x", ">", ">gv", "Indent right")
map("x", "<C-s>", function()
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  utils.save()
end, "Save")
map("n", "<leader>U", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd("Undotree")
end, "Undo tree")
