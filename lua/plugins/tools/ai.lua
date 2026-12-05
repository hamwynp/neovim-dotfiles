-- Claude Code inside Neovim (claudecode.nvim). Uses your normal `claude` login, no API key.
--   <leader>ac  open / close Claude in a split on the right
--   <leader>as  (visual) send the selection to Claude; in neo-tree/oil: add that file
--   <leader>ab  add the current file to Claude's context
--   When Claude proposes an edit it opens as a diff: <leader>aa accept, <leader>ad reject.
-- Running `claude` in another terminal also works: type /ide there and pick Neovim.
return {
  "coder/claudecode.nvim",
  dependencies = { "folke/snacks.nvim" },
  init = function()
    -- In the Claude terminal, <C-w> is Neovim's window key (<C-w>w, <C-w>h, ...) instead of
    -- Claude's "delete word" (use Alt+Backspace for that). Other terminals are unchanged.
    vim.api.nvim_create_autocmd("TermOpen", {
      group = vim.api.nvim_create_augroup("user_claude_term", { clear = true }),
      callback = function(args)
        if vim.api.nvim_buf_get_name(args.buf):match("claude") then
          vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], { buffer = args.buf, desc = "Window command" })
        end
      end,
    })
  end,
  opts = {
    terminal = { split_side = "right", split_width_percentage = 0.38 },
    diff_opts = { layout = "vertical", open_in_new_tab = false },
  },
  cmd = {
    "ClaudeCode",
    "ClaudeCodeFocus",
    "ClaudeCodeSelectModel",
    "ClaudeCodeAdd",
    "ClaudeCodeSend",
    "ClaudeCodeTreeAdd",
    "ClaudeCodeStatus",
    "ClaudeCodeStart",
    "ClaudeCodeStop",
    "ClaudeCodeOpen",
    "ClaudeCodeClose",
    "ClaudeCodeDiffAccept",
    "ClaudeCodeDiffDeny",
    "ClaudeCodeCloseAllDiffs",
  },
  keys = {
    { "<leader>ac", "<cmd>ClaudeCode<CR>", desc = "Toggle Claude" },
    { "<leader>af", "<cmd>ClaudeCodeFocus<CR>", desc = "Focus Claude" },
    { "<leader>ar", "<cmd>ClaudeCode --resume<CR>", desc = "Resume a past Claude chat" },
    { "<leader>aC", "<cmd>ClaudeCode --continue<CR>", desc = "Continue last Claude chat" },
    { "<leader>am", "<cmd>ClaudeCodeSelectModel<CR>", desc = "Pick Claude model" },
    { "<leader>ab", "<cmd>ClaudeCodeAdd %<CR>", desc = "Add current file" },
    { "<leader>as", "<cmd>ClaudeCodeSend<CR>", mode = "x", desc = "Send selection to Claude" },
    { "<leader>as", "<cmd>ClaudeCodeTreeAdd<CR>", desc = "Add file to Claude", ft = { "neo-tree", "oil" } },
    { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<CR>", desc = "Accept Claude's edit" },
    { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<CR>", desc = "Reject Claude's edit" },
  },
}
