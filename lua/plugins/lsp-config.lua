return {
  {
    "williamboman/mason.nvim",
    lazy = false,
    priority = 900,
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "ts_ls",
          "texlab",
          "html",
          "cssls",
          "emmet_ls",
          "pyright",
          "bashls",
          "gopls",
          "marksman",
          "jsonls",
          "jdtls",
        },      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      local jdtls_launcher = "/home/hammy/.local/share/nvim/mason/packages/jdtls/bin/jdtls"
      local function is_jdk(path)
        return vim.fn.executable(path .. "/bin/javac") == 1
      end

      local function build_java_runtimes()
        local runtime_candidates = {
          { name = "JavaSE-17", path = "/usr/lib/jvm/java-17-openjdk", default = true },
          { name = "JavaSE-21", path = "/usr/lib/jvm/java-21-openjdk" },
          { name = "JavaSE-26", path = "/usr/lib/jvm/java-26-openjdk" },
        }
        local runtimes = {}

        for _, runtime in ipairs(runtime_candidates) do
          if is_jdk(runtime.path) then
            table.insert(runtimes, runtime)
          end
        end

        return runtimes
      end

      local jdtls_java_candidates = {
        "/usr/lib/jvm/java-26-openjdk",
        "/usr/lib/jvm/java-21-openjdk",
        "/usr/lib/jvm/java-17-openjdk",
        "/usr/lib/jvm/default",
      }
      local jdtls_java = vim.fn.exepath("java")

      for _, candidate in ipairs(jdtls_java_candidates) do
        if is_jdk(candidate) then
          jdtls_java = candidate .. "/bin/java"
          break
        end
      end

      -- 🧩 Lua
      vim.lsp.config["lua_ls"] = {
        capabilities = capabilities,
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
          },
        },
      }
      vim.lsp.enable("lua_ls")

      -- 🧩 TypeScript
      vim.lsp.config["ts_ls"] = {
        capabilities = capabilities,
      }
      vim.lsp.enable("ts_ls")

      -- 🧩 LaTeX (texlab): disable builds, let vimtex do it
      vim.lsp.config["texlab"] = {
        capabilities = capabilities,
        settings = {
          texlab = {
            build = {
              onSave = false,   -- vimtex handles compilation
            },
            chktex = {
              onOpenAndSave = true,
            },
          },
        },
      }
      vim.lsp.enable("texlab")

      -- 🧩 HTML
      vim.lsp.config["html"] = {
        capabilities = capabilities,
      }
      vim.lsp.enable("html")

      -- 🧩 CSS
      vim.lsp.config["cssls"] = {
        capabilities = capabilities,
      }
      vim.lsp.enable("cssls")

      -- 🧩 Emmet
      vim.lsp.config["emmet_ls"] = {
        capabilities = capabilities,
        filetypes = { "html", "css", "javascriptreact", "typescriptreact" },
        init_options = { html = { options = { ["bem.enabled"] = true } } },
        on_attach = function(client, bufnr)
          vim.keymap.set({ "n", "i" }, "<C-y>,", function()
            vim.lsp.buf.execute_command({ command = "emmet.expandAbbreviation" })
          end, { buffer = bufnr, desc = "Emmet expand" })
        end,
      }
      vim.lsp.enable("emmet_ls")

      -- 🧩 Java
      vim.lsp.config["jdtls"] = {
        capabilities = capabilities,
        cmd = {
          jdtls_launcher,
          "--java-executable",
          jdtls_java,
        },
        root_markers = {
          ".git",
          "mvnw",
          "gradlew",
          "pom.xml",
          "build.gradle",
          "build.gradle.kts",
        },
        settings = {
          java = {
            configuration = {
              runtimes = build_java_runtimes(),
            },
          },
        },
      }
      vim.lsp.enable("jdtls")

      -- 🧩 Same capabilities for Mason-installed servers without custom settings.
      -- They pick up Mason binaries automatically once ensure_installed above installs them.
      for _, server in ipairs({ "pyright", "bashls", "gopls", "marksman", "jsonls" }) do
        vim.lsp.config[server] = { capabilities = capabilities }
        vim.lsp.enable(server)
      end

      -- ⚙️ Diagnostics
      vim.diagnostic.config({
        virtual_text = { prefix = "●", spacing = 2 },
        signs = true,
        severity_sort = true,
        underline = true,
        float = { border = "rounded" },
      })
    end,
  },
}
