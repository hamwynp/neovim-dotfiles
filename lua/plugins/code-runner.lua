return {
	"akinsho/toggleterm.nvim",
	config = function()
		require("toggleterm").setup({
			open_mapping = [[<A-s>]],
			direction = "float",
			float_opts = { border = "curved" },
			close_on_exit = false, -- keep terminal open
		})

		local Terminal = require("toggleterm.terminal").Terminal
		local terminals = {}

		function _G.run_file()
			local ft = vim.bo.filetype
			local file = vim.fn.expand("%:p")
			local cmd = ({
				python = "python3 -u " .. file,
				c = "gcc -I '"
					.. vim.fn.expand("%:p:h")
					.. "' '"
					.. file
					.. "' -o '"
					.. vim.fn.expand("%:r")
					.. "' && '"
					.. vim.fn.expand("%:r")
					.. "'",
				cpp = "g++ '" .. file .. "' -o '" .. vim.fn.expand("%:r") .. "' && '" .. vim.fn.expand("%:r") .. "'",
				javascript = "node " .. file,
				rust = "cargo run",
                java = "java " .. file,
			})[ft]

			if not cmd then
				print("No runner defined for " .. ft)
				return
			end

			-- kill previous terminal if exists
			if terminals[ft] then
				terminals[ft]:close()
			end

			-- create new terminal each time
			terminals[ft] = Terminal:new({
				cmd = cmd,
				hidden = false,
				direction = "float",
				close_on_exit = false,
			})

			terminals[ft]:toggle()
		end

		-- inside code-runner.lua, after defining _G.run_file()
		vim.keymap.set("n", "<A-s>", _G.run_file, { noremap = true, silent = true })
	end,
}
