return {
  "akinsho/bufferline.nvim",
  version = "*",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
    "catppuccin/nvim", -- optional, for theme integration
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
          vim.cmd("bdelete " .. n)
        end,
        right_mouse_command = function(n)
          vim.cmd("bdelete " .. n)
        end,
      },
    }

    -- Catppuccin theme integration
    if (vim.g.colors_name or ""):find("catppuccin") then
      local ok_theme, catppuccin = pcall(require, "catppuccin.groups.integrations.bufferline")
      if ok_theme then
        opts.highlights = catppuccin.get()
      end
    end

    bufferline.setup(opts)
  end,
}

