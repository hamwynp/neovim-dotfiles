return {
	{
		"williamboman/mason.nvim",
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
					"ts_ls", -- ✅ updated name
					"texlab",
				},
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			-- 🧩 Lua
			vim.lsp.config["lua_ls"] = {
				capabilities = capabilities,
				settings = {
					Lua = {
						diagnostics = { globals = { "vim" } },
					},
				},
			}

			-- 🧩 TypeScript
			vim.lsp.config["ts_ls"] = {
				capabilities = capabilities,
			}

			-- 🧩 LaTeX
			vim.lsp.config["texlab"] = {
				capabilities = capabilities,
				settings = {
					texlab = {
						build = {
							executable = "latexmk",
							args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
							onSave = true,
						},
						forwardSearch = {
							executable = "zathura",
							args = { "--synctex-forward", "%l:1:%f", "%p" },
						},
						chktex = { onOpenAndSave = true },
					},
				},
			}

			-- ✅ Enable all servers
			vim.lsp.enable("lua_ls")
			vim.lsp.enable("ts_ls")
			vim.lsp.enable("texlab")

			-- ⚙️ Diagnostic configuration
      
      vim.diagnostic.config({
        virtual_text = false,
        signs = true,
        severity_sort = true,
        underline = {
          severity = {
            min = vim.diagnostic.severity.ERROR,
          },
        },
        float = { border = "rounded" },
      })
		end,
	},
}

