return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	opt = {
    autoinstall = true,

		highlight = {
			enable = true,
			additional_vim_regex_highlighting = false,
		},
		indent = {
			enable = true,
		},
	},
	config = function(_, opts)
		require("nvim-treesitter.config").setup(opts)
	end,
}
