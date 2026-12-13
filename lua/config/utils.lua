local M = {}

-- Recently closed files, newest last
M.closed_buffers = {}

local function is_real_buf(b)
  return vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted and vim.bo[b].filetype ~= "neo-tree"
end

local function neighbour(buf)
  local bufs = vim.tbl_filter(is_real_buf, vim.api.nvim_list_bufs())
  for i, b in ipairs(bufs) do
    if b == buf then return bufs[i - 1] or bufs[i + 1] end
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
      local ok, err = pcall(
        vim.api.nvim_buf_call,
        buf,
        function() vim.cmd(name ~= "" and "write" or "confirm write") end
      )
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

  if name ~= "" and vim.bo[buf].buftype == "" then table.insert(M.closed_buffers, name) end
  if vim.api.nvim_buf_is_valid(buf) then
    local ok, err = pcall(vim.api.nvim_buf_delete, buf, { force = force })
    if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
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

--- Write the current buffer. If it has no file name yet, ask for one first (vim.ui.input, so snacks.input).
--- on_saved runs only after a successful write.
function M.save(on_saved)
  local buf = vim.api.nvim_get_current_buf()
  local function done()
    if on_saved then on_saved() end
  end

  if vim.api.nvim_buf_get_name(buf) ~= "" or vim.bo[buf].buftype ~= "" then
    local ok, err = pcall(vim.cmd, "write")
    if not ok then return vim.notify(tostring(err), vim.log.levels.ERROR) end
    return done()
  end

  vim.ui.input({
    prompt = "Save as",
    default = vim.fn.fnamemodify(vim.fn.getcwd(), ":~") .. "/",
    completion = "file",
  }, function(input)
    if not input or vim.trim(input) == "" or input:sub(-1) == "/" then return end
    local path = vim.fn.fnamemodify(vim.fn.expand(vim.trim(input)), ":p")
    if vim.fn.filereadable(path) == 1 then
      local choice = vim.fn.confirm(("%s exists. Overwrite?"):format(vim.fn.fnamemodify(path, ":~")), "&Yes\n&No", 2)
      if choice ~= 1 then return end
    end
    vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
    vim.api.nvim_buf_call(buf, function()
      local ok, err = pcall(vim.cmd, "write! " .. vim.fn.fnameescape(path))
      if not ok then return vim.notify(tostring(err), vim.log.levels.ERROR) end
      if vim.bo.filetype == "" then vim.cmd("filetype detect") end
      done()
    end)
  end)
end

return M
