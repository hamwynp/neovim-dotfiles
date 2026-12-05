local M = {}

-- Recently closed files, newest last
M.closed_buffers = {}

local function is_real_buf(b)
  return vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted and vim.bo[b].filetype ~= "neo-tree"
end

local function neighbour(buf)
  local bufs = vim.tbl_filter(is_real_buf, vim.api.nvim_list_bufs())
  for i, b in ipairs(bufs) do
    if b == buf then
      return bufs[i - 1] or bufs[i + 1]
    end
  end
  return bufs[1]
end

--- Close a buffer without wrecking the window layout. Never discards changes silently.
function M.close_buffer(buf)
  buf = (buf and buf ~= 0) and buf or vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype == "neo-tree" then
    vim.notify("Use <leader>n to close the file tree", vim.log.levels.WARN)
    return
  end

  local name = vim.api.nvim_buf_get_name(buf)
  local force = vim.bo[buf].buftype == "terminal"

  if vim.bo[buf].modified and not force then
    local label = name ~= "" and vim.fn.fnamemodify(name, ":t") or "[No Name]"
    local choice = vim.fn.confirm(("Save changes to %s?"):format(label), "&Yes\n&No\n&Cancel", 3)
    if choice == 1 then
      local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
        vim.cmd(name ~= "" and "write" or "confirm write")
      end)
      if not ok or vim.bo[buf].modified then
        vim.notify("Not closed, save failed: " .. tostring(err or ""), vim.log.levels.ERROR)
        return
      end
    elseif choice == 2 then
      force = true
    else
      return
    end
  end

  local target = neighbour(buf) or vim.api.nvim_create_buf(true, false)
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.api.nvim_win_set_buf(win, target)
  end

  if name ~= "" and vim.bo[buf].buftype == "" then
    table.insert(M.closed_buffers, name)
  end
  if vim.api.nvim_buf_is_valid(buf) then
    local ok, err = pcall(vim.api.nvim_buf_delete, buf, { force = force })
    if not ok then
      vim.notify(tostring(err), vim.log.levels.ERROR)
    end
  end
end

--- Anthropic API key for minuet (AI completion), or nil when none is set up
function M.minuet_key()
  local env = vim.env.MINUET_ANTHROPIC_API_KEY
  if env and env ~= "" then
    return env
  end
  local file = vim.fn.expand("~/.config/anthropic/minuet-key")
  if vim.fn.filereadable(file) == 1 then
    local key = vim.trim(vim.fn.readfile(file)[1] or "")
    return key ~= "" and key or nil
  end
end

function M.reopen_last_closed()
  while #M.closed_buffers > 0 do
    local last = table.remove(M.closed_buffers)
    if vim.fn.filereadable(last) == 1 then
      vim.cmd.edit(vim.fn.fnameescape(last))
      return
    end
  end
  vim.notify("No recently closed buffer to reopen")
end

return M
