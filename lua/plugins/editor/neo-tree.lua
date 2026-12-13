-- File browser with yazi's keys (behaviour in config/tree.lua). ? lists every key.
local tree = require("config.tree")

local function key(fn, desc) return { fn, desc = desc } end

return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  lazy = false,
  keys = { { "<leader>n", tree.toggle, desc = "File tree" } },
  config = function()
    tree.setup()
    require("neo-tree").setup({
      close_if_last_window = true, -- don't leave a lone tree after :q,
      popup_border_style = "rounded",
      log_level = { file = vim.log.levels.INFO, console = vim.log.levels.WARN }, -- no toast for every action
      hide_root_node = true, -- the path is in the winbar instead
      sort_function = tree.natural_sort,
      event_handlers = { { event = "after_render", handler = tree.paint } },
      filesystem = {
        bind_to_cwd = false, -- browsing around doesn't change the project directory
        use_libuv_file_watcher = true,
        follow_current_file = { enabled = false }, -- config/tree.lua does it
        filtered_items = {
          hide_dotfiles = true,
          hide_gitignored = false,
          hide_ignored = false,
          show_hidden_count = false,
        },
        window = {
          fuzzy_finder_mappings = { ["<CR>"] = "close_keep_filter" }, -- Enter keeps the filter, Esc drops it
          mappings = {
            -- neo-tree defaults that would get in the way of yazi's keys
            ["/"] = "none", -- plain search, with n / N
            ["H"] = key(tree.back, "Back"),
            ["L"] = key(tree.forward, "Forward"),
            ["D"] = key(tree.delete, "Delete for good"),
            ["#"] = "none",
            ["f"] = { "fuzzy_finder", desc = "Filter" },
            ["<C-x>"] = { "open_split", desc = "Open in split below" },
            ["<bs>"] = "none",
            ["."] = key(tree.toggle_hidden, "Toggle hidden files"),
            ["i"] = { "show_file_details", desc = "File details" },
            ["b"] = "none",
            ["o"] = { "open", nowait = true, desc = "Open / unfold" },
            ["oc"] = "none",
            ["od"] = "none",
            ["og"] = "none",
            ["om"] = "none",
            ["on"] = "none",
            ["os"] = "none",
            ["ot"] = "none",
            [",m"] = { "order_by_modified", desc = "Sort by modified time" },
            [",b"] = { "order_by_created", desc = "Sort by created time" },
            [",s"] = { "order_by_size", desc = "Sort by size" },
            [",e"] = { "order_by_type", desc = "Sort by type" },
            [",n"] = key(tree.sort_default, "Sort by name"),
          },
        },
      },
      window = {
        position = "left",
        width = 30,
        mappings = {
          ["<space>"] = "none", -- keep <leader> working inside the tree

          ["l"] = key(tree.enter, "Enter directory / open file"),
          ["<Right>"] = key(tree.enter, "Enter directory / open file"),
          ["h"] = key(tree.leave, "Parent directory"),
          ["<Left>"] = key(tree.leave, "Parent directory"),
          ["<cr>"] = { "open", desc = "Open / unfold" },
          ["O"] = key(tree.open_external, "Open with system default"),
          ["<C-v>"] = { "open_vsplit", desc = "Open in split right" },
          ["t"] = { "open_tabnew", desc = "Open in new tab" },

          ["gh"] = key(tree.go("~"), "Go home"),
          ["gc"] = key(tree.go("~/.config"), "Go to ~/.config"),
          ["gd"] = key(tree.go("~/Downloads"), "Go to downloads"),
          ["gu"] = key(tree.go("~/Desktop/university"), "Go to university"),
          ["gt"] = key(tree.go("~/.local/share/Trash/files"), "Go to trash"),
          ["g<space>"] = key(tree.go_ask, "Go to..."),
          ["Z"] = key(tree.zoxide, "Jump with zoxide"),
          ["z"] = key(tree.find, "Find file below here"),
          ["s"] = key(tree.find, "Find file below here"),
          ["S"] = key(tree.grep, "Search text below here"),

          ["<Tab>"] = key(tree.select, "Select"),
          ["<C-a>"] = key(tree.select_all, "Select all"),
          ["<esc>"] = key(tree.escape, "Clear selection / filter"),
          ["y"] = key(tree.yank, "Yank"),
          ["x"] = key(tree.cut, "Cut"),
          ["p"] = key(tree.paste, "Paste"),
          ["Y"] = { "clear_clipboard", desc = "Cancel yank" },
          ["X"] = { "clear_clipboard", desc = "Cancel yank" },
          ["d"] = key(tree.trash, "Trash"),
          ["u"] = { "undo", desc = "Undo trash" },
          ["a"] = key(tree.create, "Create (end with / for a directory)"),
          ["r"] = { "rename", desc = "Rename" },

          ["cc"] = key(tree.copy(":p"), "Copy path"),
          ["cd"] = key(tree.copy(":h"), "Copy directory path"),
          ["cf"] = key(tree.copy(":t"), "Copy file name"),
          ["cn"] = key(tree.copy(":t:r"), "Copy name without extension"),

          ["P"] = {
            "toggle_preview",
            config = { use_float = true, use_snacks_image = true, use_image_nvim = false },
            desc = "Preview",
          },
          ["J"] = { "scroll_preview", config = { direction = -5 }, desc = "Scroll preview down" },
          ["K"] = { "scroll_preview", config = { direction = 5 }, desc = "Scroll preview up" },
          ["<C-t>"] = key(tree.terminal, "Terminal here"),
          ["~"] = { "show_help", desc = "Help" },

          ["<C-s>"] = "none",
          ["c"] = "none",
          ["m"] = "none",
          ["w"] = "none",
          ["C"] = "none",
          ["T"] = "none",
          ["U"] = "none",
          ["A"] = "none",
          ["e"] = "none",
          ["<C-r>"] = "none",
        },
      },
      default_component_configs = {
        indent = { with_expanders = false, indent_marker = "│", last_indent_marker = "╰" },
        icon = { use_filtered_colors = false },
        modified = { symbol = "●" },
        name = { trailing_slash = false, use_git_status_colors = true, use_filtered_colors = false },
        git_status = { symbols = { unstaged = "󰄱", staged = "󰱒" } },
      },
    })
  end,
}
