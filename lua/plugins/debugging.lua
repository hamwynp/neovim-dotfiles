return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio",
    "jay-babu/mason-nvim-dap.nvim",
    "williamboman/mason.nvim",
  },

  config = function()
    local dap = require("dap")
    local dapui = require("dapui")
    local mason_dap = require("mason-nvim-dap")

    -- 🧩 Setup Mason integration
    mason_dap.setup({
      ensure_installed = {
        "python",              -- debugpy
        "bash",                -- bash-debug-adapter
        "java-debug-adapter",  -- Java
      },
      automatic_installation = true,
    })

    -- 🚀 Optional: setup handlers manually (since setup_handlers is gone)
    mason_dap.setup_handlers = nil
    mason_dap.setup_adapters = nil
    mason_dap.setup_configurations = nil

    -- If the adapters are installed, mason-nvim-dap automatically registers them.

    -- 🧠 Setup DAP-UI
    dapui.setup()

    require("dapui").setup({
    -- Disable inline text
    -- This ensures the floating diagnostics only show when you press <leader>dl
    -- Default values are ok, just override render options
       render = { 
         max_type_length = nil,
         max_value_lines = nil,
         highlight = "Comment",
         inline = false,
       }
    })
    -- 🔄 Auto open/close UI with debugging sessions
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
  end,
}
