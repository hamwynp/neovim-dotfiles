-- Local web server that reloads the browser on save (<leader>ls / <leader>lq)

-- ⚠️ Source moved off GitHub to Forgejo (GitHub repo is removed 2026-10-31).
--    lazy.nvim needs the explicit URL for non-GitHub sources.
-- ⚠️ v0.2.0+ uses vim.g.live_server instead of setup()
vim.g.live_server = {
  -- port = 5500,             -- uncomment to set a fixed port
  -- browser = false,         -- set false to disable auto-opening the browser
  -- debounce = 120,          -- reload debounce in ms
}

return {
  url = "https://forge.barrettruth.com/barrettruth/live-server.nvim",
  lazy = false,
  keys = {
    { "<leader>ls", "<cmd>LiveServerStart<CR>", desc = "Start live server" },
    { "<leader>lq", "<cmd>LiveServerStop<CR>", desc = "Stop live server" },
  },
  -- No build step: v0.2.0 serves entirely in Lua (no npm dependency).
  -- No config function – everything is read from vim.g.live_server
  -- and the commands LiveServerStart / LiveServerStop come from the plugin.
}
