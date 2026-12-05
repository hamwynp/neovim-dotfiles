return {
  "kdheepak/lazygit.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = "LazyGit",
  keys = {
    { "<leader>gg", "<cmd>LazyGit<CR>", desc = "LazyGit" },
    { "<leader>lg", "<cmd>LazyGit<CR>", desc = "LazyGit" }, -- old binding, kept for muscle memory
  },
}
