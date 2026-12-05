-- Floating command line, search box and message history.
-- Notifications still go through snacks (noice hands them to vim.notify).
return {
  "folke/noice.nvim",
  event = "VeryLazy",
  dependencies = { "MunifTanjim/nui.nvim" },
  opts = {
    cmdline = { view = "cmdline_popup" },
    messages = { view = "notify", view_search = "virtualtext" },
    notify = { enabled = false }, -- snacks.notifier owns vim.notify
    lsp = {
      progress = { enabled = true },
      hover = { enabled = true },
      signature = { enabled = false }, -- blink.cmp shows signatures
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
      },
    },
    routes = {
      -- hide "written", "x lines yanked", "N fewer lines" and similar chatter
      {
        filter = {
          event = "msg_show",
          any = {
            { find = "%d+L, %d+B" },
            { find = "; after #%d+" },
            { find = "; before #%d+" },
            { find = "%d fewer lines" },
            { find = "%d more lines" },
          },
        },
        opts = { skip = true },
      },
    },
    presets = {
      bottom_search = true, -- / and ? stay at the bottom
      command_palette = true, -- : popup and completion menu together
      long_message_to_split = true, -- long messages open in a split
      lsp_doc_border = true,
    },
  },
  keys = {
    { "<leader>fm", "<cmd>Noice history<CR>", desc = "Message history" },
    {
      "<S-Enter>",
      function() require("noice").redirect(vim.fn.getcmdline()) end,
      mode = "c",
      desc = "Send command output to a split",
    },
    {
      "<C-f>",
      function()
        if not require("noice.lsp").scroll(4) then return "<C-f>" end
      end,
      mode = { "n", "s" },
      silent = true,
      expr = true,
      desc = "Scroll hover down",
    },
    {
      "<C-b>",
      function()
        if not require("noice.lsp").scroll(-4) then return "<C-b>" end
      end,
      mode = { "n", "s" },
      silent = true,
      expr = true,
      desc = "Scroll hover up",
    },
  },
}
