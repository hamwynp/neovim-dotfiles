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
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      extensions = { ["ui-select"] = { require("telescope.themes").get_dropdown({}) } },
    })
    telescope.load_extension("ui-select")
    telescope.load_extension("fzf")
  end,
}
