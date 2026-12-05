-- AI code completion with Claude (minuet-ai.nvim)
--
-- Key: put your Anthropic API key in ~/.config/anthropic/minuet-key (chmod 600),
-- or export MINUET_ANTHROPIC_API_KEY. A separate name on purpose: a global
-- ANTHROPIC_API_KEY would also be picked up by Claude Code.
--
-- Usage (insert mode):
--   <A-y>       ask Claude now, results in the completion menu
--   <A-]>/<A-[> ask Claude now / cycle suggestions as inline ghost text
--   <A-l>       accept the whole ghost suggestion, <A-L> one line, <A-w> one word
--   <A-e>       dismiss
-- <leader>uA toggles automatic ghost suggestions while you type (this buffer).
-- Nothing is sent automatically until you toggle it on. Restart nvim after adding the key.

return {
  "milanglacier/minuet-ai.nvim",
  cond = function()
    return require("config.utils").minuet_key() ~= nil -- not loaded at all without a key
  end,
  dependencies = { "nvim-lua/plenary.nvim" },
  event = "InsertEnter",
  cmd = "Minuet",
  keys = {
    { "<leader>uA", "<cmd>Minuet virtualtext toggle<CR>", desc = "Toggle AI suggestions (buffer)" },
  },
  opts = {
    provider = "claude",
    n_completions = 1, -- one suggestion per request keeps cost down
    context_window = 12000, -- characters of surrounding code sent with each request
    request_timeout = 6,
    throttle = 1500,
    debounce = 500,
    notify = "warn",
    provider_options = {
      claude = {
        model = "claude-opus-5-5",
        api_key = function()
          return require("config.utils").minuet_key()
        end,
        max_tokens = 1024, -- room for its (adaptive) thinking plus the completion
        stream = true,
        optional = {
          output_config = { effort = "low" }, -- quick answers; completions don't need deep reasoning
          fallbacks = "default", -- if Opus declines, the API retries on a suitable model
        },
        transform = {
          function(data)
            data.headers["anthropic-beta"] = "server-side-fallback-2026-07-01"
            return data
          end,
        },
      },
    },
    virtualtext = {
      auto_trigger_ft = {}, -- off until <leader>uA
      show_on_completion_menu = false,
      keymap = {
        accept = "<A-l>",
        accept_line = "<A-L>",
        accept_word = "<A-w>",
        next = "<A-]>",
        prev = "<A-[>",
        dismiss = "<A-e>",
      },
    },
    blink = { enable_auto_complete = false }, -- only on <A-y>
  },
}
