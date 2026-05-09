return {
	"nvim-lualine/lualine.nvim",
	config = function()
		require("lualine").setup({
			option = {
				theme = "poimandres",
			},
		})
	end,
}
