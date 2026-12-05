-- The full keymap list: j / k scroll, any other key just closes it
local function show_all_keymaps()
  local state = require("which-key.state")
  local view = require("which-key.view")
  local keys = require("which-key.config").keys
  local check, down, up = state.check, keys.scroll_down, keys.scroll_up

  keys.scroll_down, keys.scroll_up = "j", "k" -- also updates the hint in the footer
  state.check = function(current, key)
    if key == nil then
      return check(current, key) -- initial draw
    end
    if (key == "j" or key == "k") and view.valid() then
      view.scroll(key == "k")
      return current.node
    end
    -- returning nothing closes the window without running the key
  end

  local ok, err = pcall(require("which-key").show, { global = true })
  state.check, keys.scroll_down, keys.scroll_up = check, down, up
  if not ok then
    error(err)
  end
end

return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      spec = {
        { "<leader>b", group = "buffers" },
        { "<leader>c", group = "code" },
        { "<leader>w", group = "windows" },
        { "gr", group = "lsp (rename / refs / actions)" },
        { "z", group = "fold / view" },
        { "<leader>d", group = "debug / diagnostics" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>gh", group = "hunks" },
        { "<leader>j", group = "java" },
        { "<leader>l", group = "latex / live server" },
        { "<leader>m", group = "notebook" },
        { "<leader>o", group = "opencode" },
        { "<leader>q", group = "session" },
        { "<leader>t", group = "test" },
        { "<leader>u", group = "toggles" },
        { "<leader>x", group = "problem lists" },
        { "gs", group = "surround" },
      },
    },
    keys = {
      {
        "<leader>?", -- Space, Shift+/
        show_all_keymaps,
        desc = "Show all keymaps",
      },
    },
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", function() require("flash").jump() end, mode = { "n", "x", "o" }, desc = "Flash jump" },
      { "S", function() require("flash").treesitter() end, mode = { "n", "x", "o" }, desc = "Flash select node" },
      { "r", function() require("flash").remote() end, mode = "o", desc = "Remote flash" },
    },
  },
  {
    "nvim-mini/mini.surround",
    event = "VeryLazy",
    opts = {
      mappings = {
        add = "gsa", delete = "gsd", replace = "gsr", find = "gsf", find_left = "gsF",
        highlight = "gsh", update_n_lines = "gsn",
      },
    },
  },
  { "nvim-mini/mini.ai", event = "VeryLazy", opts = { n_lines = 500 } },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Project problems" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "File problems" },
      { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>", desc = "Symbol outline" },
      { "<leader>xr", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", desc = "References / definitions" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<CR>", desc = "Quickfix list" },
      { "<leader>xt", "<cmd>Trouble todo toggle<CR>", desc = "TODOs" },
    },
  },
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TodoTelescope", "TodoTrouble" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous TODO" },
      { "<leader>ft", "<cmd>TodoTelescope<CR>", desc = "Find TODOs" },
    },
  },
  {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      default_file_explorer = false, -- neo-tree stays the default
      delete_to_trash = true,
      view_options = { show_hidden = true },
    },
    keys = { { "-", "<cmd>Oil<CR>", desc = "Edit parent directory" } },
  },
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      { "<leader>qs", function() require("persistence").load() end, desc = "Restore session for this folder" },
      { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Restore last session" },
      { "<leader>qS", function() require("persistence").select() end, desc = "Pick a session" },
      { "<leader>qd", function() require("persistence").stop() end, desc = "Don't save this session" },
    },
  },
}
