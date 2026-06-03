return {
	"nvim-lualine/lualine.nvim",
	config = function()
		require("lualine").setup({
			options = {
				theme = require("themes.poimandres_darker").lualine(),
			},
		})
	end,
}
