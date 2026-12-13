-- Names of the language servers attached to the current buffer
local function lsp_names()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    if client.name ~= "render-markdown" then table.insert(names, client.name) end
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
        section_separators = { left = "", right = "" }, -- flat bar; only the mode is a pill
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = {
          {
            "mode",
            fmt = function(m) return m:sub(1, 1) .. m:sub(2):lower() end, -- "Normal", not "NORMAL"
            separator = { left = "", right = "" },
            padding = 1,
          },
        },
        lualine_b = { "branch", { "diff", symbols = { added = " ", modified = " ", removed = " " } } },
        lualine_c = {
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { "filename", path = 1, symbols = { modified = " ●", readonly = " 󰌾", unnamed = "[No Name]" } },
        },
        lualine_x = {
          { "%S", padding = { left = 0, right = 1 } }, -- pending keys (showcmd), since cmdheight is 0
          { "diagnostics", symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " } },
          { macro, color = { fg = "#f38ba8" } },
          { lsp_names, color = { fg = "#3b3f54" } },
          { "encoding", cond = function() return vim.bo.fileencoding ~= "utf-8" end },
          { "fileformat", cond = function() return vim.bo.fileformat ~= "unix" end },
        },
        lualine_y = { { "progress", padding = { left = 1, right = 0 } } },
        lualine_z = { { "location", padding = { left = 1, right = 1 } } },
      },
      extensions = { "neo-tree", "lazy", "mason", "trouble", "toggleterm", "quickfix", "oil", "nvim-dap-ui" },
    }
  end,
}
