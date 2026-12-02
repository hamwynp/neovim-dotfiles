local function nt(fn)
  return function()
    fn(require("neotest"))
  end
end

return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "nvim-treesitter/nvim-treesitter",
    "nvim-neotest/neotest-python",
    { "fredrikaverpil/neotest-golang", version = "*" },
    "marilari88/neotest-vitest",
    "nvim-neotest/neotest-jest",
    "mrcjkb/rustaceanvim",
  },
  keys = {
    { "<leader>tr", nt(function(n) n.run.run() end), desc = "Run nearest test" },
    { "<leader>tf", nt(function(n) n.run.run(vim.fn.expand("%")) end), desc = "Run test file" },
    { "<leader>td", nt(function(n) n.run.run({ strategy = "dap" }) end), desc = "Debug nearest test" },
    { "<leader>ts", nt(function(n) n.summary.toggle() end), desc = "Test summary" },
    { "<leader>to", nt(function(n) n.output.open({ enter = true }) end), desc = "Test output" },
    { "<leader>tx", nt(function(n) n.run.stop() end), desc = "Stop tests" },
  },
  config = function()
    -- neotest talks to its helper over "localhost", which can resolve to ::1 on one
    -- side and 127.0.0.1 on the other ("connection refused"). Pin it to IPv4.
    local serverstart = vim.fn.serverstart
    vim.fn.serverstart = function(address)
      if address == "localhost:0" then
        address = "127.0.0.1:0"
      end
      if address then
        return serverstart(address)
      end
      return serverstart()
    end

    require("neotest").setup({
      adapters = {
        require("neotest-python"),
        require("neotest-golang")({}),
        require("neotest-vitest"),
        require("neotest-jest")({}),
        require("rustaceanvim.neotest"),
      },
    })
  end,
}
