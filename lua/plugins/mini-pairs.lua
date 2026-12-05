-- Note: skip_next / skip_ts / skip_unbalanced / markdown are LazyVim-only extras,
-- plain mini.pairs ignores them, so they were removed.
return {
  "nvim-mini/mini.pairs",
  event = "InsertEnter",
  opts = {
    modes = { insert = true, command = true, terminal = false },
  },
}
