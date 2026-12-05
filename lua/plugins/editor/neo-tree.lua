return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  lazy = false,
  keys = { { "<leader>n", "<cmd>Neotree toggle<CR>", desc = "File tree" } },
  config = function()
    require("neo-tree").setup({
      close_if_last_window = true, -- don't leave a lone tree after :q,
      filesystem = {
        bind_to_cwd = true,
        use_libuv_file_watcher = true,
        follow_current_file = { enabled = true },
        filtered_items = {
          hide_dotfiles = true,
          hide_gitignored = false,
        },
      },
      window = {
        position = "left",
        width = 32,
        mappings = { ["<space>"] = "none" }, -- keep <leader> working inside the tree
      },
      default_component_configs = {
        indent = { with_expanders = true },
        git_status = { symbols = { unstaged = "󰄱", staged = "󰱒" } },
      },
    })
  end,
}
