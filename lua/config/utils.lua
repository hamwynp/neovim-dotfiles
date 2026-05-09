-- ~/.config/nvim/lua/config/utils.lua
local M = {}

-- Stack of last closed buffers (for Ctrl+Shift+T)
M.closed_buffers = {}

local function is_real_buf(b)
	if not vim.api.nvim_buf_is_valid(b) then
		return false
	end
	if not vim.api.nvim_buf_get_option(b, "buflisted") then
		return false
	end
	local ft = vim.api.nvim_buf_get_option(b, "filetype")
	if ft == "neo-tree" or ft == "NvimTree" or ft == "toggleterm" then
		return false
	end
	return true
end

-- Returns the nearest buffer to the left or right in bufferline order
local function get_nearest_buffer(cur_buf)
	local bufs = vim.tbl_filter(is_real_buf, vim.api.nvim_list_bufs())
	if #bufs == 0 then return nil end

	-- find index of current buffer
	local cur_index
	for i, b in ipairs(bufs) do
		if b == cur_buf then
			cur_index = i
			break
		end
	end

	-- pick left neighbor if exists, else right neighbor
	if cur_index and cur_index > 1 then
		return bufs[cur_index - 1]
	elseif cur_index and cur_index < #bufs then
		return bufs[cur_index + 1]
	else
		return bufs[1]
	end
end

function M.smart_close_buffer()
	local cur_win = vim.api.nvim_get_current_win()
	local cur_buf = vim.api.nvim_get_current_buf()
	local cur_name = vim.api.nvim_buf_get_name(cur_buf)

	if cur_name:match("neo%-tree") then
		vim.notify("Use Neo-tree controls to close the sidebar", vim.log.levels.WARN)
		return
	end

	-- push current buffer to closed stack
	if cur_name ~= "" then
		table.insert(M.closed_buffers, cur_name)
	end

	-- pick next buffer to switch to
	local target_buf = get_nearest_buffer(cur_buf)

	-- switch to target buffer safely
	if target_buf then
		pcall(vim.api.nvim_win_set_buf, cur_win, target_buf)
	else
		vim.cmd("enew")
	end

	-- delete current buffer safely
	local ok, _ = pcall(vim.api.nvim_buf_delete, cur_buf, {})
	if not ok then
		pcall(vim.api.nvim_buf_delete, cur_buf, { force = true })
	end

	-- ensure Neo-tree did not gain focus accidentally
	local cur_buf_after = vim.api.nvim_get_current_buf()
	local cur_name_after = vim.api.nvim_buf_get_name(cur_buf_after)
	if cur_name_after:match("neo%-tree") then
		pcall(vim.cmd, "wincmd l")
		local check_buf = vim.api.nvim_get_current_buf()
		if vim.api.nvim_buf_get_name(check_buf):match("neo%-tree") then
			pcall(vim.cmd, "wincmd p")
		end
	end
end

function M.reopen_last_closed()
	local last = table.remove(M.closed_buffers)
	if last and vim.fn.filereadable(last) == 1 then
		vim.cmd("edit " .. last)
	else
		vim.notify("No recently closed buffer to reopen", vim.log.levels.INFO)
	end
end

return M

