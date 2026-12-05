-- Key-hint popup after <leader>; <leader>? lists every keymap
-- The full keymap list: j / k scroll, any other key just closes it
local function show_all_keymaps()
  local state = require("which-key.state")
  local view = require("which-key.view")
  local keys = require("which-key.config").keys
  local check, down, up = state.check, keys.scroll_down, keys.scroll_up

  keys.scroll_down, keys.scroll_up = "j", "k" -- also updates the hint in the footer
  state.check = function(current, key)
    if key == nil then
      return check(current, key) -- initial draw
    end
    if (key == "j" or key == "k") and view.valid() then
      view.scroll(key == "k")
      return current.node
    end
    -- returning nothing closes the window without running the key
  end

  local ok, err = pcall(require("which-key").show, { global = true })
  state.check, keys.scroll_down, keys.scroll_up = check, down, up
  if not ok then
    error(err)
  end
end

return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      spec = {
        { "<leader>b", group = "buffers" },
        { "<leader>c", group = "code" },
        { "<leader>w", group = "windows" },
        { "gr", group = "lsp (rename / refs / actions)" },
        { "z", group = "fold / view" },
        { "<leader>d", group = "debug / diagnostics" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>gh", group = "hunks" },
        { "<leader>j", group = "java" },
        { "<leader>l", group = "latex / live server" },
        { "<leader>m", group = "notebook" },
        { "<leader>o", group = "opencode" },
        { "<leader>q", group = "session" },
        { "<leader>t", group = "test" },
        { "<leader>u", group = "toggles" },
        { "<leader>x", group = "problem lists" },
        { "gs", group = "surround" },
      },
    },
    keys = {
      {
        "<leader>?", -- Space, Shift+/
        show_all_keymaps,
        desc = "Show all keymaps",
      },
    },
  },
}
