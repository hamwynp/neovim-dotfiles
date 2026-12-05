-- Fuzzy finder (snacks picker): files, text, buffers, symbols, git.
-- Same keys telescope used. Inside the picker: <C-j>/<C-k> move, <Esc> closes,
-- <Tab> marks several items, <C-q> sends the results to the quickfix list.
local function pick(source, opts)
  return function()
    Snacks.picker[source](opts)
  end
end

return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      ui_select = true, -- vim.ui.select (code actions, session list, ...) uses the picker
      sources = {
        files = { hidden = true }, -- dotfiles too; .git and gitignored files stay hidden
        grep = { hidden = true },
        buffers = { current = false, sort_lastused = true },
      },
      win = { input = { keys = { ["<Esc>"] = { "close", mode = { "n", "i" } } } } },
    },
  },
  keys = {
    { "<C-p>", pick("files"), desc = "Find files" },
    { "<leader>ff", pick("files"), desc = "Find files" },
    { "<leader>fg", pick("grep"), desc = "Search in project" },
    { "<leader>fb", pick("buffers"), desc = "Buffers" },
    { "<leader>fr", pick("recent"), desc = "Recent files" },
    { "<leader>fh", pick("help"), desc = "Help" },
    { "<leader>fk", pick("keymaps"), desc = "Keymaps" },
    { "<leader>fs", pick("lsp_symbols"), desc = "Symbols in file" },
    { "<leader>fS", pick("lsp_workspace_symbols"), desc = "Symbols in project" },
    { "<leader>fR", pick("lsp_references"), desc = "References" },
    { "<leader>fw", pick("grep_word"), mode = { "n", "x" }, desc = "Search word / selection" },
    { "<leader>f.", pick("resume"), desc = "Resume last search" },
    { "<leader>fd", pick("diagnostics"), desc = "Diagnostics" },
    { "<leader>f/", pick("lines"), desc = "Search in file" },
    { "<leader>f:", pick("command_history"), desc = "Command history" },
    { "<leader>fc", pick("files", { cwd = vim.fn.stdpath("config") }), desc = "Neovim config files" },
    { "<leader>gs", pick("git_status"), desc = "Changed files" },
    { "<leader>gc", pick("git_log"), desc = "Commits" },
    { "<leader>gb", pick("git_branches"), desc = "Branches" },
  },
}
