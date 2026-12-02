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
map("n", "K", vim.lsp.buf.hover, "Hover")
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

-- Live server
map("n", "<leader>ls", "<cmd>LiveServerStart<CR>", "Start live server")
map("n", "<leader>lq", "<cmd>LiveServerStop<CR>", "Stop live server")
map("n", "<leader>lg", "<cmd>LazyGit<CR>", "LazyGit")
