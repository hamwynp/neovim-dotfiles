return {
  "barrett-ruth/live-server.nvim",
  build = "npm install -g live-server",
  config = true,
  keys = {
    { "<leader>ls", "<cmd>LiveServerStart<cr>", desc = "Start live server" },
    { "<leader>lq", "<cmd>LiveServerStop<cr>", desc = "Stop live server" },
  },
}
