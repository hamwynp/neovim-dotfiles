-- Claude completions (minuet) only when an API key is set up; see plugins/ai.lua
local has_ai = require("config.utils").minuet_key() ~= nil
local sources = { "lazydev", "lsp", "path", "snippets", "buffer" }
if has_ai then
  table.insert(sources, "minuet")
end

return {
  "saghen/blink.cmp",
  version = "1.*",
  dependencies = { "rafamadriz/friendly-snippets", "folke/lazydev.nvim" },
  opts = {
    keymap = {
      preset = "enter",
      ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      ["<C-b>"] = { "scroll_documentation_up", "fallback" },
      ["<C-f>"] = { "scroll_documentation_down", "fallback" },
      -- ask Claude (minuet) for a completion right now
      ["<A-y>"] = has_ai and {
        function(cmp)
          cmp.show({ providers = { "minuet" } })
        end,
      } or nil,
    },
    completion = {
      menu = {
        border = "rounded",
        draw = {
          treesitter = { "lsp" }, -- colour the labels like real code
          columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "source_name" } },
        },
      },
      documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
      ghost_text = { enabled = true }, -- preview the selected item inline
    },
    signature = { enabled = true, window = { border = "rounded" } },
    cmdline = { completion = { menu = { auto_show = true } } },
    sources = {
      default = sources,
      providers = {
        lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
        minuet = has_ai and {
          name = "Claude",
          module = "minuet.blink",
          async = true,
          timeout_ms = 6000, -- match minuet's request_timeout
          score_offset = 50,
        } or nil,
      },
    },
  },
}
