local utils = require("config.utils")
local map = function(mode, lhs, rhs, desc, extra)
  vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { silent = true, desc = desc }, extra or {}))
end

-- Debugging
local function dap(method)
  return function()
    require("dap")[method]()
  end
end
map("n", "<leader>dt", dap("toggle_breakpoint"), "Toggle breakpoint")
map("n", "<leader>dB", function()
  require("dap").set_breakpoint(vim.fn.input("Condition: "))
end, "Conditional breakpoint")
map("n", "<leader>dc", dap("continue"), "Start / continue")
map("n", "<leader>di", dap("step_into"), "Step into")
map("n", "<leader>do", dap("step_over"), "Step over")
map("n", "<leader>dO", dap("step_out"), "Step out")
map("n", "<leader>dq", dap("terminate"), "Terminate")
map("n", "<leader>dr", function()
  require("dap").repl.toggle()
end, "Debug REPL")
map("n", "<leader>du", function()
  require("dapui").toggle()
end, "Toggle debug UI")
map({ "n", "x" }, "<leader>de", function()
  require("dapui").eval()
end, "Evaluate expression")

-- LSP
map("n", "K", function()
  vim.lsp.buf.hover({ border = "rounded" })
end, "Hover")
-- built in since 0.11: grn rename, gra code action, grr references, gri implementation,
-- grt type definition, gO document symbols
map("n", "gd", vim.lsp.buf.definition, "Go to definition")
map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")

-- Diagnostics
map("n", "<leader>dl", vim.diagnostic.open_float, "Line diagnostics")
map("n", "<leader>dn", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, "Next diagnostic")
map("n", "<leader>dp", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, "Previous diagnostic")
map("n", "<leader>dd", vim.diagnostic.setqflist, "Diagnostics to quickfix")

-- Files
map("n", "<leader>n", "<cmd>Neotree toggle<CR>", "File tree")
map("n", "<C-s>", "<cmd>write<CR>", "Save")
map("i", "<C-s>", "<Esc><cmd>write<CR>", "Save")
map("n", "<A-q>", "<cmd>quit!<CR>", "Force quit window")
map("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>", "Clear search highlight")

-- Comments (built-in gc, with ts-comments)
for _, lhs in ipairs({ "<C-_>", "<C-/>" }) do
  map("n", lhs, "gcc", "Toggle comment", { remap = true })
  map("x", lhs, "gc", "Toggle comment", { remap = true })
end

-- Buffers
map("n", "<A-w>", function()
  utils.close_buffer()
end, "Close buffer")
map("n", "<Tab>", "<cmd>BufferLineCycleNext<CR>", "Next buffer")
map("n", "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", "Previous buffer")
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

-- More buffers
map("n", "<leader>bd", function()
  utils.close_buffer()
end, "Close buffer")
map("n", "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", "Close other buffers")
map("n", "<leader>bp", "<cmd>BufferLineTogglePin<CR>", "Pin buffer")
map("n", "<leader>bb", "<cmd>BufferLinePick<CR>", "Pick buffer")
map("n", "<leader>b<", "<cmd>BufferLineMovePrev<CR>", "Move buffer left")
map("n", "<leader>b>", "<cmd>BufferLineMoveNext<CR>", "Move buffer right")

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
map("x", "<C-s>", "<Esc><cmd>write<CR>", "Save")
map("n", "<leader>U", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd("Undotree")
end, "Undo tree")

-- Live server
map("n", "<leader>ls", "<cmd>LiveServerStart<CR>", "Start live server")
map("n", "<leader>lq", "<cmd>LiveServerStop<CR>", "Stop live server")
