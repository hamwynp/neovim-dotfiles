-- Plugin manager bootstrap and setup; plugin specs live in lua/plugins/<category>/
-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins.core" },   -- treesitter, LSP + Mason, completion, formatting
    { import = "plugins.ui" },     -- snacks, noice, statusline, tab bar, which-key
    { import = "plugins.editor" }, -- picker, file trees, motions, comments, lists, sessions
    { import = "plugins.git" },    -- gitsigns, diffview, lazygit
    { import = "plugins.tools" },  -- terminal + runner, debugger, tests, AI
    { import = "plugins.lang" },   -- Java, LaTeX, markdown, notebooks, web, Lua
  },
  rocks = { enabled = false }, -- no plugin here needs luarocks
  install = { colorscheme = { "poimandres-darker" } },
  checker = { enabled = true, notify = false, frequency = 86400 }, -- daily, shown as a count in :Lazy
  change_detection = { notify = false },
  ui = { border = "rounded", backdrop = 100 },
  performance = {
    rtp = {
      disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
    },
  },
})
