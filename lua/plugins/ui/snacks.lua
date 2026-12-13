-- snacks.nvim: animations and small UI pieces in one plugin
-- (fuzzy picker in editor/picker.lua; here: animated indent guides, notifications, vim.ui.input, toggles)
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    animate = { duration = 18, easing = "outQuad", fps = 120 },
    scroll = { enabled = false }, -- jumps are instant; <leader>uS turns the animation on for a session
    indent = {
      indent = { char = "│", hl = "SnacksIndent" },
      scope = { char = "│", hl = "SnacksIndentScope" },
      animate = { style = "out", duration = { step = 15, total = 300 } },
      filter = function(buf)
        return vim.g.snacks_indent ~= false
          and vim.b[buf].snacks_indent ~= false
          and vim.bo[buf].buftype == ""
          and not vim.tbl_contains({ "markdown", "help", "snacks_dashboard" }, vim.bo[buf].filetype)
      end,
    },
    notifier = { timeout = 3000, style = "compact", top_down = true },
    input = {}, -- nicer vim.ui.input (rename, opencode ask, ...)
    words = { debounce = 150 }, -- highlight other uses of the word under the cursor; ]] / [[ jump
    bigfile = {}, -- huge files open without LSP/treesitter slowing everything down
    quickfile = {},
    -- the <leader>u menu: plain names, with a green switch for on and a grey one for off
    toggle = { wk_desc = { enabled = "", disabled = "" }, color = { enabled = "green", disabled = "grey" } },
    statuscolumn = { folds = { open = false, git_hl = true } },
    styles = {
      notification = { focusable = false, wo = { wrap = true } }, -- <C-w>w skips notifications
      input = { relative = "cursor", row = -3, col = 0 },
    },
    dashboard = { enabled = false }, -- no start screen; nvim opens on an empty buffer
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
          get = function() return vim.diagnostic.config().virtual_lines ~= false end,
          set = function(on)
            vim.diagnostic.config({ virtual_lines = on and { current_line = false } or false, virtual_text = not on })
          end,
        }):map("<leader>uv")
        t.new({
          id = "conceal",
          name = "Conceal",
          get = function() return vim.wo.conceallevel > 0 end, -- render-markdown uses 3, others 2
          set = function(on) vim.wo[0][0].conceallevel = on and 2 or 0 end,
        }):map("<leader>uc")
        t.new({
          id = "format_on_save",
          name = "Format on save",
          get = function() return vim.g.format_on_save == true end,
          set = function(on) vim.g.format_on_save = on end,
        }):map("<leader>uf")
        t.new({
          id = "inline_blame",
          name = "Inline blame",
          get = function() return require("gitsigns.config").config.current_line_blame == true end,
          set = function(on) require("gitsigns").toggle_current_line_blame(on) end,
        }):map("<leader>ub")
        t.new({
          id = "sticky_header",
          name = "Sticky function header",
          get = function() return require("treesitter-context").enabled() end,
          set = function(on)
            require("treesitter-context")[on and "enable" or "disable"]()
            -- it would otherwise stay hidden until the cursor moves
            if on then
              vim.defer_fn(
                function() vim.api.nvim_exec_autocmds("WinScrolled", { group = "treesitter_context_update" }) end,
                250
              )
            end
          end,
        }):map("<leader>ut")
        t.new({
          id = "bidi",
          name = "Persian / RTL text",
          get = function() return require("config.bidi").get() end,
          set = function(on) require("config.bidi").set(on) end,
        }):map("<leader>ur")
      end,
    })
  end,
}
