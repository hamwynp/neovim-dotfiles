-- Run the "# %%" cell around the cursor
local function run_cell()
  local last = vim.fn.line("$")
  local first = vim.fn.search([[^# %%]], "bcnW")
  local next_marker = vim.fn.search([[^# %%]], "nW")
  local from = first == 0 and 1 or first + 1
  local to = next_marker == 0 and last or next_marker - 1
  while to > from and vim.fn.getline(to):match("^%s*$") do
    to = to - 1
  end
  if from <= to then
    vim.fn.MoltenEvaluateRange(from, to)
  end
end

return {
  {
    -- opens .ipynb files as plain "# %%" scripts and writes them back
    "GCBallesteros/jupytext.nvim",
    lazy = false,
    opts = { style = "percent", output_extension = "auto", force_ft = nil },
  },
  {
    -- plots inside the terminal; loaded only when molten asks for it
    "3rd/image.nvim",
    lazy = true,
    build = false,
    opts = {
      backend = "kitty", -- supported by Ghostty
      processor = "magick_cli",
      integrations = {},
      max_height_window_percentage = 50,
      window_overlap_clear_enabled = true,
    },
  },
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    build = ":UpdateRemotePlugins",
    -- must not be lazy-loaded: lazy's stubs would delete the remote plugin's commands
    lazy = false,
    init = function()
      local graphics = vim.env.TERM == "xterm-ghostty" or vim.env.TERM == "xterm-kitty"
      vim.g.molten_image_provider = graphics and "image.nvim" or "none"
      vim.g.molten_auto_open_output = false
      vim.g.molten_virt_text_output = true
      vim.g.molten_virt_lines_off_by_1 = true
      vim.g.molten_output_win_max_height = 20
    end,
    keys = {
      { "<leader>mi", "<cmd>MoltenInit<CR>", desc = "Start kernel" },
      { "<leader>mc", run_cell, desc = "Run cell" },
      { "<leader>ml", "<cmd>MoltenEvaluateLine<CR>", desc = "Run line" },
      { "<leader>mv", ":<C-u>MoltenEvaluateVisual<CR>gv", mode = "x", desc = "Run selection" },
      { "<leader>mr", "<cmd>MoltenReevaluateCell<CR>", desc = "Re-run cell" },
      { "<leader>mo", "<cmd>noautocmd MoltenEnterOutput<CR>", desc = "Open output" },
      { "<leader>mh", "<cmd>MoltenHideOutput<CR>", desc = "Hide output" },
      { "<leader>mx", "<cmd>MoltenInterrupt<CR>", desc = "Interrupt kernel" },
      { "<leader>mq", "<cmd>MoltenDeinit<CR>", desc = "Stop kernel" },
    },
  },
}
