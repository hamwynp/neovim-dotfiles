-- snacks.nvim: animations and small UI pieces in one plugin
-- (smooth scrolling, animated indent guides, notifications, dashboard, vim.ui.input, toggles)
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    animate = { duration = 18, easing = "outQuad", fps = 120 },
    scroll = { animate = { duration = { step = 12, total = 180 }, easing = "outQuad" } },
    indent = {
      indent = { char = "│", hl = "SnacksIndent" },
      scope = { char = "│", hl = "SnacksIndentScope" },
      animate = { style = "out", duration = { step = 15, total = 300 } },
      filter = function(buf)
        return vim.g.snacks_indent ~= false and vim.b[buf].snacks_indent ~= false and vim.bo[buf].buftype == ""
          and not vim.tbl_contains({ "markdown", "help", "snacks_dashboard" }, vim.bo[buf].filetype)
      end,
    },
    notifier = { timeout = 3000, style = "compact", top_down = true },
    input = {}, -- nicer vim.ui.input (rename, opencode ask, ...)
    words = { debounce = 150 }, -- highlight other uses of the word under the cursor; ]] / [[ jump
    bigfile = {}, -- huge files open without LSP/treesitter slowing everything down
    quickfile = {},
    statuscolumn = { folds = { open = false, git_hl = true } },
    styles = {
      notification = { wo = { wrap = true } },
      input = { relative = "cursor", row = -3, col = 0 },
    },
    dashboard = {
      preset = {
        keys = {
          { icon = " ", key = "f", desc = "Find file", action = ":Telescope find_files" },
          { icon = " ", key = "r", desc = "Recent files", action = ":Telescope oldfiles" },
          { icon = " ", key = "g", desc = "Search text", action = ":Telescope live_grep" },
          { icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
          { icon = " ", key = "s", desc = "Restore session", section = "session" },
          { icon = " ", key = "c", desc = "Config", action = ":Telescope find_files cwd=" .. vim.fn.stdpath("config") },
          { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
          { icon = " ", key = "m", desc = "Mason", action = ":Mason" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 1 },
        { icon = " ", title = "Recent in this folder", section = "recent_files", cwd = true, limit = 6, indent = 2, padding = 1 },
        { section = "startup" },
      },
    },
  },
  keys = {
    { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss notifications" },
    { "<leader>fn", function() Snacks.notifier.show_history() end, desc = "Notification history" },
    { "<leader>z", function() Snacks.zen() end, desc = "Zen mode" },
    { "<leader>cR", function() Snacks.rename.rename_file() end, desc = "Rename file (updates imports)" },
    { "<leader>go", function() Snacks.gitbrowse() end, mode = { "n", "x" }, desc = "Open in browser (GitHub)" },
    { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next reference" },
    { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Previous reference" },
  },
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        local t = Snacks.toggle
        t.option("wrap", { name = "Wrap" }):map("<leader>uw")
        t.option("spell", { name = "Spelling" }):map("<leader>us")
        t.option("relativenumber", { name = "Relative numbers" }):map("<leader>ul")
        t.diagnostics():map("<leader>ud")
        t.inlay_hints():map("<leader>uh")
        t.treesitter():map("<leader>uT")
        t.indent():map("<leader>ui")
        t.scroll():map("<leader>uS")
        t.animate():map("<leader>ua")
        t.zen():map("<leader>uz")
        t.new({
          id = "virtual_lines",
          name = "Diagnostic lines",
          get = function()
            return vim.diagnostic.config().virtual_lines ~= false
          end,
          set = function(on)
            vim.diagnostic.config({ virtual_lines = on and { current_line = false } or false, virtual_text = not on })
          end,
        }):map("<leader>uv")
        t.option("conceallevel", { off = 0, on = 2, name = "Conceal" }):map("<leader>uc")
      end,
    })
  end,
}
