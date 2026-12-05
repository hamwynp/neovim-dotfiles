return {
  "akinsho/bufferline.nvim",
  version = "*",
  lazy = false, -- the tab bar is visible from startup
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    { "<Tab>", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
    { "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
    { "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", desc = "Close other buffers" },
    { "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Pin buffer" },
    { "<leader>bb", "<cmd>BufferLinePick<CR>", desc = "Pick buffer" },
    { "<leader>b<", "<cmd>BufferLineMovePrev<CR>", desc = "Move buffer left" },
    { "<leader>b>", "<cmd>BufferLineMoveNext<CR>", desc = "Move buffer right" },
  },
  config = function()
    local ok, bufferline = pcall(require, "bufferline")
    if not ok then
      return
    end

    local devicons = require("nvim-web-devicons")

    local opts = {
      options = {
        mode = "buffers",
        diagnostics = "nvim_lsp",
        show_buffer_close_icons = false,
        show_close_icon = false,
        separator_style = "slant",
        always_show_bufferline = true,

        diagnostics_indicator = function(_, _, diag)
          local ret = ""
          if diag.error then
            ret = ret .. " " .. diag.error .. " "
          end
          if diag.warning then
            ret = ret .. " " .. diag.warning
          end
          return vim.trim(ret)
        end,

        offsets = {
          {
            filetype = "neo-tree",
            text = "Neo-tree",
            highlight = "Directory",
            text_align = "left",
          },
        },

        -- replaces LazyVim icon fetching
        get_element_icon = function(opts)
          local icon, hl = devicons.get_icon_by_filetype(opts.filetype)
          return icon, hl
        end,

        -- mouse close
        close_command = function(n)
          require("config.utils").close_buffer(n)
        end,
        right_mouse_command = function(n)
          require("config.utils").close_buffer(n)
        end,
      },
    }

    local c = require("themes.poimandres_darker").colors
    opts.highlights = {
      background = { fg = c.fg_dim, bg = c.bg },
      buffer_selected = { fg = c.white, bg = c.bg_highlight, bold = true, italic = false },
      buffer_visible = { fg = c.fg, bg = c.bg },
      fill = { bg = c.bg },
      separator = { fg = c.border, bg = c.bg },
      separator_selected = { fg = c.border, bg = c.bg_highlight },
      separator_visible = { fg = c.border, bg = c.bg },
      indicator_selected = { fg = c.cyan, bg = c.bg_highlight },
      modified = { fg = c.yellow, bg = c.bg },
      modified_selected = { fg = c.yellow, bg = c.bg_highlight },
      duplicate = { fg = c.fg_dim, bg = c.bg },
      duplicate_selected = { fg = c.fg, bg = c.bg_highlight },
    }

    bufferline.setup(opts)
  end,
}
