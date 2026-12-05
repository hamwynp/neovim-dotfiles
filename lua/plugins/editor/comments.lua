-- gcc / <C-/> comment toggling that understands JSX and embedded code,
-- plus TODO / FIXME highlighting (]t [t, <leader>ft)
return {
  { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TodoTrouble" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous TODO" },
      { "<leader>ft", function() Snacks.picker.todo_comments() end, desc = "Find TODOs" },
    },
  },
}
