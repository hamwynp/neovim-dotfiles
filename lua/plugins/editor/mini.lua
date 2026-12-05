-- mini.nvim pieces: auto-pairs, surround (gs...), extra text objects (a( af ia ...)
-- Note: skip_next / skip_ts / skip_unbalanced / markdown are LazyVim-only extras,
-- plain mini.pairs ignores them, so they were removed.
return {
  {
    "nvim-mini/mini.pairs",
    event = "InsertEnter",
    opts = {
      modes = { insert = true, command = true, terminal = false },
    },
  },
  {
    "nvim-mini/mini.surround",
    event = "VeryLazy",
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        replace = "gsr",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        update_n_lines = "gsn",
      },
    },
  },
  { "nvim-mini/mini.ai", event = "VeryLazy", opts = { n_lines = 500 } },
}
