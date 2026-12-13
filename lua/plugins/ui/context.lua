-- Keeps the first line of the function / class / block you are inside pinned to the top
return {
  "nvim-treesitter/nvim-treesitter-context",
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    max_lines = 3, -- never take more than three lines
    multiline_threshold = 1, -- long signatures: first line only
    trim_scope = "outer",
    mode = "topline", -- follows scrolling, not the cursor, so it doesn't flicker while moving
    min_window_height = 15,
    on_attach = function(buf) return vim.bo[buf].filetype ~= "markdown" end, -- headings are drawn by render-markdown
  },
  keys = {
    {
      "[x",
      function() require("treesitter-context").go_to_context(vim.v.count1) end,
      desc = "Go to enclosing function",
    },
  },
}
