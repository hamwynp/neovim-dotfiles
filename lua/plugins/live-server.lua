-- ~/.config/nvim/lua/plugins/live-server.lua

-- ⚠️ v0.2.0+ uses vim.g.live_server instead of setup()
vim.g.live_server = {
  -- root = vim.fn.getcwd(),   -- uncomment to force a specific directory
  -- port = 5500,             -- uncomment to set a fixed port
  -- open = true,             -- auto open browser (true by default)
}

return {
  "barrett-ruth/live-server.nvim",
  build = "npm install -g live-server",
  lazy = false
  -- No config function – everything is read from vim.g.live_server
  -- and the commands LiveServerStart / LiveServerStop come from the plugin.
}
