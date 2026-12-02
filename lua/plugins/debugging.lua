return {
  "mfussenegger/nvim-dap",
  dependencies = {
    { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
    "jay-babu/mason-nvim-dap.nvim",
    "williamboman/mason.nvim",
    "mfussenegger/nvim-dap-python",
    "leoluz/nvim-dap-go",
  },
  config = function()
    local dap, dapui = require("dap"), require("dapui")
    local mason = vim.fn.stdpath("data") .. "/mason"

    -- C, C++, Rust and Bash adapters + launch configs
    require("mason-nvim-dap").setup({
      ensure_installed = {}, -- installs are handled by mason-tool-installer
      automatic_installation = false,
      handlers = {
        function(config)
          require("mason-nvim-dap").default_setup(config)
        end,
        -- configured below or by dedicated plugins
        python = function() end,
        delve = function() end,
        javadbg = function() end,
        javatest = function() end,
        js = function() end,
      },
    })

    require("dap-python").setup(mason .. "/packages/debugpy/venv/bin/python")
    require("dap-go").setup()

    -- JavaScript / TypeScript
    dap.adapters["pwa-node"] = {
      type = "server",
      host = "127.0.0.1", -- "localhost" can resolve to ::1 and miss the server
      port = "${port}",
      executable = { command = mason .. "/bin/js-debug-adapter", args = { "${port}", "127.0.0.1" } },
    }
    for _, ft in ipairs({ "javascript", "typescript" }) do
      dap.configurations[ft] = {
        { type = "pwa-node", request = "launch", name = "Launch file", program = "${file}", cwd = "${workspaceFolder}" },
        { type = "pwa-node", request = "attach", name = "Attach to process", processId = require("dap.utils").pick_process, cwd = "${workspaceFolder}" },
      }
    end

    dapui.setup()
    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end

    vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
    vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "Visual" })
  end,
}
