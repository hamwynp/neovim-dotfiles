local function pick(name)
  return function()
    require("telescope.builtin")[name]()
  end
end

return {
  "nvim-telescope/telescope.nvim",
  version = "*",
  lazy = false,
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-ui-select.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  keys = {
    { "<C-p>", pick("find_files"), desc = "Find files" },
    { "<leader>ff", pick("find_files"), desc = "Find files" },
    { "<leader>fg", pick("live_grep"), desc = "Search in project" },
    { "<leader>fb", pick("buffers"), desc = "Buffers" },
    { "<leader>fr", pick("oldfiles"), desc = "Recent files" },
    { "<leader>fh", pick("help_tags"), desc = "Help" },
    { "<leader>fk", pick("keymaps"), desc = "Keymaps" },
    { "<leader>fs", pick("lsp_document_symbols"), desc = "Symbols in file" },
    { "<leader>fw", pick("grep_string"), desc = "Search word under cursor" },
    { "<leader>f.", pick("resume"), desc = "Resume last search" },
    { "<leader>fd", pick("diagnostics"), desc = "Diagnostics" },
    { "<leader>fS", pick("lsp_dynamic_workspace_symbols"), desc = "Symbols in project" },
    { "<leader>fR", pick("lsp_references"), desc = "References" },
    { "<leader>f/", pick("current_buffer_fuzzy_find"), desc = "Search in file" },
    { "<leader>f:", pick("command_history"), desc = "Command history" },
    {
      "<leader>fc",
      function()
        require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
      end,
      desc = "Neovim config files",
    },
    { "<leader>gs", pick("git_status"), desc = "Changed files" },
    { "<leader>gc", pick("git_commits"), desc = "Commits" },
    { "<leader>gb", pick("git_branches"), desc = "Branches" },
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      defaults = {
        prompt_prefix = "    ",
        selection_caret = " ",
        sorting_strategy = "ascending",
        layout_config = { prompt_position = "top", width = 0.87, height = 0.8, preview_width = 0.55 },
        path_display = { "filename_first" },
        file_ignore_patterns = { "%.git/", "node_modules/", "__pycache__/" },
        mappings = {
          i = {
            ["<C-j>"] = "move_selection_next",
            ["<C-k>"] = "move_selection_previous",
            ["<Esc>"] = "close", -- one Esc closes, no normal-mode detour
          },
        },
      },
      pickers = {
        find_files = { hidden = true }, -- dotfiles too (.git is ignored above)
        live_grep = { additional_args = { "--hidden" } },
        buffers = { sort_mru = true, ignore_current_buffer = true },
      },
      extensions = { ["ui-select"] = { require("telescope.themes").get_dropdown({}) } },
    })
    telescope.load_extension("ui-select")
    telescope.load_extension("fzf")
  end,
}
