-- Names of the language servers attached to the current buffer
local function lsp_names()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    if client.name ~= "render-markdown" then
      table.insert(names, client.name)
    end
  end
  return #names > 0 and (" " .. table.concat(names, " ")) or ""
end

-- "recording @q" while a macro is being recorded (the mode line is hidden)
local function macro()
  local reg = vim.fn.reg_recording()
  return reg ~= "" and ("󰑋 @" .. reg) or ""
end

return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  init = function()
    vim.o.laststatus = 0 -- hide the plain statusline until lualine draws (no flicker)
  end,
  opts = function()
    vim.o.laststatus = 3
    return {
      options = {
        theme = require("themes.poimandres_darker").lualine(),
        globalstatus = true,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
        lualine_b = { "branch", { "diff", symbols = { added = " ", modified = " ", removed = " " } } },
        lualine_c = {
          { "diagnostics", symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " } },
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { "filename", path = 1, symbols = { modified = " ●", readonly = " 󰌾", unnamed = "[No Name]" } },
        },
        lualine_x = {
          { macro, color = { fg = "#f38ba8" } },
          { lsp_names, color = { fg = "#767c9d" } },
          { "encoding", cond = function() return vim.bo.fileencoding ~= "utf-8" end },
          { "fileformat", cond = function() return vim.bo.fileformat ~= "unix" end },
        },
        lualine_y = { "progress" },
        lualine_z = { { "location", separator = { right = "" }, left_padding = 2 } },
      },
      extensions = { "neo-tree", "lazy", "mason", "trouble", "toggleterm", "quickfix", "oil", "nvim-dap-ui" },
    }
  end,
}
