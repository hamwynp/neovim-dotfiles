return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		local languages = {
			"html",
			"css",
			"javascript",
			"typescript",
			"tsx",
			"json",
			"lua",
			"vim",
			"vimdoc",
			"bash",
			"python",
			"go",
			"java",
			"markdown",
			"markdown_inline",
			"yaml",
			"toml",
			"regex",
			"comment",
			"diff",
			"gitcommit",
		}

		ts.setup({})
		local installed = ts.get_installed("parsers")
		local missing = vim.tbl_filter(function(lang)
			return not vim.list_contains(installed, lang)
		end, languages)

		if #missing > 0 then
			ts.install(missing)
		end

		vim.api.nvim_create_autocmd("FileType", {
			pattern = languages,
			callback = function(args)
				pcall(vim.treesitter.start, args.buf)
			end,
		})
	end,
}
