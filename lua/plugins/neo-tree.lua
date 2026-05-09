return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  lazy = false,
  config = function()
    require("neo-tree").setup({
      use_libuv_file_watcher = true,
      close_if_last_window = false,
      filesystem = {
        bind_to_cwd = true,
        follow_current_file = { enabled = true },
        filtered_items = {
          hide_dotfiles = true,
          hide_gitignored = false,
        },
      },
      window = {
        position = "left",
        width = 32,
      },
    })

    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        if not vim.fn.exists("t:neo_tree_open") then
          vim.cmd("Neotree show left")
        end
      end,
    })
  end,
}

