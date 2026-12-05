-- Jump anywhere on screen: s + two letters; S selects a code block
return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", function() require("flash").jump() end, mode = { "n", "x", "o" }, desc = "Flash jump" },
      { "S", function() require("flash").treesitter() end, mode = { "n", "x", "o" }, desc = "Flash select node" },
      { "r", function() require("flash").remote() end, mode = "o", desc = "Remote flash" },
    },
  },
}
