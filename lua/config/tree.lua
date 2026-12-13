-- Makes neo-tree behave like yazi: one directory at a time, l goes in, h goes out, the cursor
-- remembers where it was in every directory, and file actions use yazi's keys.
-- plugins/editor/neo-tree.lua maps the keys to the functions here.

local M = {}

local api, uv = vim.api, vim.uv

local last_in = {} -- directory -> the entry that was hovered there
local back, forward = {}, {} -- visited directories, for H / L

local function fs() return require("neo-tree.sources.filesystem") end
local function renderer() return require("neo-tree.ui.renderer") end
local function tree_state() return require("neo-tree.sources.manager").get_state("filesystem") end
local function exists(path) return path ~= nil and uv.fs_lstat(path) ~= nil end

--- The entry under the cursor. Nil on messages and in an empty directory.
local function hovered(state)
  local node = state.tree and state.tree:get_node()
  if node and (node.type == "file" or node.type == "directory") and node.path ~= state.path then return node end
end

local function remember(state)
  local node = hovered(state)
  if node then last_in[state.path] = node.path end
end

--- Show `dir`, with the cursor on `target` or on whatever was hovered there last.
local function show(state, dir, target)
  target = target or last_in[dir]
  if not exists(target) then target = nil end
  if dir ~= state.path then state.selected = {} end
  -- neo-tree's own navigate() waits 100 ms first; this doesn't
  fs()._navigate_internal(state, dir, target, function()
    if not (state.winid and api.nvim_win_is_valid(state.winid)) then return end
    -- neo-tree won't reveal the directory we just left (its old root), so focus it here
    if not (target and renderer().focus_node(state, target, true)) then
      api.nvim_win_set_cursor(state.winid, { 1, 0 })
    end
    M.paint(state)
  end, false)
end

local function cd(state, dir, target)
  dir = vim.fs.normalize(dir)
  local stat = uv.fs_stat(dir)
  if not stat or stat.type ~= "directory" then return vim.notify("No such directory: " .. dir, vim.log.levels.WARN) end
  if dir == state.path and not target then return end
  remember(state)
  if dir ~= state.path then
    back[#back + 1] = state.path
    forward = {}
  end
  show(state, dir, target)
end

local function jump(from, to)
  return function(state)
    local dir = table.remove(from())
    if not dir then return end
    remember(state)
    table.insert(to(), state.path)
    show(state, dir)
  end
end

M.back = jump(function() return back end, function() return forward end)
M.forward = jump(function() return forward end, function() return back end)

function M.enter(state)
  local node = hovered(state)
  if not node then return end
  if node.type == "directory" then
    cd(state, node.path)
  else
    remember(state)
    require("neo-tree.sources.filesystem.commands").open(state)
  end
end

function M.leave(state)
  local parent = vim.fs.dirname(state.path)
  if parent and parent ~= state.path then cd(state, parent, state.path) end
end

function M.go(dir)
  return function(state) cd(state, vim.fn.expand(dir)) end
end

function M.go_ask(state)
  vim.ui.input(
    { prompt = "Go to", default = vim.fn.fnamemodify(state.path, ":~") .. "/", completion = "dir" },
    function(dir)
      if dir and dir ~= "" then cd(state, vim.fn.expand(dir)) end
    end
  )
end

function M.zoxide(state)
  Snacks.picker.zoxide({
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.schedule(function()
          if renderer().window_exists(state) then api.nvim_set_current_win(state.winid) end
          cd(state, item.file)
        end)
      end
    end,
  })
end

function M.find(state) Snacks.picker.files({ cwd = state.path }) end
function M.grep(state) Snacks.picker.grep({ cwd = state.path }) end

-- Selecting ------------------------------------------------------------------------------------

function M.select(state)
  local node = hovered(state)
  if node then
    state.selected[node.path] = not state.selected[node.path] or nil
    renderer().redraw(state)
  end
  pcall(api.nvim_win_set_cursor, 0, { api.nvim_win_get_cursor(0)[1] + 1, 0 })
end

function M.select_all(state)
  for line = 1, api.nvim_buf_line_count(state.bufnr) do
    local node = state.tree:get_node(line)
    if node and (node.type == "file" or node.type == "directory") and node.path ~= state.path then
      state.selected[node.path] = true
    end
  end
  renderer().redraw(state)
end

--- Add the lines of the visual selection to the selected entries, then run `action`.
local function with_visual(action)
  return function()
    local state = tree_state()
    local a, b = vim.fn.line("v"), vim.fn.line(".")
    api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
    for line = math.min(a, b), math.max(a, b) do
      local node = state.tree:get_node(line)
      if node and (node.type == "file" or node.type == "directory") and node.path ~= state.path then
        state.selected[node.path] = true
      end
    end
    state.config = {}
    if action then return action(state) end
    renderer().redraw(state)
  end
end

--- The selected entries or, with none selected, the hovered one. (neo-tree's own commands act on
--- the selection plus the hovered entry, which is not what you want for a delete.)
local function targets(state)
  local nodes = {}
  for path in pairs(state.selected or {}) do
    local node = state.tree:get_node(path)
    if node then nodes[#nodes + 1] = node end
  end
  if #nodes == 0 then nodes[1] = hovered(state) end
  return nodes
end

function M.escape(state)
  state.selected = {}
  if state.search_pattern then return fs().reset_search(state, true) end
  require("neo-tree.sources.filesystem.commands").cancel(state)
  renderer().redraw(state)
end

-- File actions ---------------------------------------------------------------------------------

local function clipboard(command)
  return function(state)
    local nodes = targets(state)
    if #nodes == 0 then return end
    state.clipboard = {} -- a new yank replaces the old one
    state.selected = {}
    require("neo-tree.sources.filesystem.commands")[command](state, nodes)
  end
end

M.yank = clipboard("copy_to_clipboard_visual")
M.cut = clipboard("cut_to_clipboard_visual")

local function remover(action)
  return function(state)
    local paths = vim.tbl_map(function(node) return node.path end, targets(state))
    if #paths == 0 then return end
    require("neo-tree.sources.filesystem.lib.fs_actions")[action](paths, function()
      state.selected = {}
      show(state, state.path, hovered(state) and hovered(state).path)
    end, state)
  end
end

M.trash = remover("trash_nodes")
M.delete = remover("delete_nodes")

--- New files and pasted ones go into the directory on screen, not into the hovered one.
local function here(command)
  return function(state)
    state.config = { insert_as = hovered(state) and "sibling" or "child" }
    require("neo-tree.sources.filesystem.commands")[command](state)
  end
end

M.create = here("add")
M.paste = here("paste_from_clipboard")

function M.toggle_hidden(state)
  state.filtered_items.visible = not state.filtered_items.visible
  local node = hovered(state)
  show(state, state.path, node and node.path)
end

function M.copy(modifier)
  return function(state)
    local node = hovered(state)
    if not node then return end
    local text = vim.fn.fnamemodify(node.path, modifier)
    vim.fn.setreg("+", text)
    vim.notify("Copied " .. text)
  end
end

function M.open_external(state)
  local node = hovered(state)
  if node then vim.ui.open(node.path) end
end

function M.terminal(state)
  vim.system({ "ghostty", "+new-window", "--working-directory=" .. state.path }, { detach = true })
end

function M.sort_default(state)
  state.sort_field_provider, state.sort = nil, nil
  local node = hovered(state)
  show(state, state.path, node and node.path)
end

--- Directories first, then names with numbers in counting order (2 before 10).
function M.natural_sort(a, b)
  if a.type ~= b.type then
    if a.type == "directory" then return true end
    if b.type == "directory" then return false end
  end
  local function key(item)
    item.natural_key = item.natural_key
      or item.path:lower():gsub("%d+", function(n)
        n = n:gsub("^0+", "")
        return ("%03d%s"):format(#n, n)
      end)
    return item.natural_key
  end
  local ka, kb = key(a), key(b)
  if ka ~= kb then return ka < kb end
  return a.path < b.path
end

-- Look -----------------------------------------------------------------------------------------

local ns = api.nvim_create_namespace("user_tree_hover")

--- The path on top, and yazi's solid bar on the hovered entry.
function M.paint(state)
  local win, buf = state.winid, state.bufnr
  if not (win and buf and api.nvim_win_is_valid(win) and api.nvim_buf_is_valid(buf)) then return end
  if api.nvim_win_get_buf(win) ~= buf then return end

  if state.path and state.current_position ~= "float" then
    local path = vim.fn.fnamemodify(state.path, ":~"):gsub("%%", "%%%%")
    local bar = "%#NeoTreeRootName# %<" .. path
    if state.search_pattern then
      bar = bar .. " %#NeoTreeFilterTerm#(filter: " .. tostring(state.search_pattern):gsub("%%", "%%%%") .. ")"
    end
    if vim.wo[win].winbar ~= bar then vim.wo[win][0].winbar = bar end
  end

  api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  if api.nvim_get_current_win() ~= win then return end
  local row = api.nvim_win_get_cursor(win)[1] - 1
  if row >= api.nvim_buf_line_count(buf) then return end
  api.nvim_buf_set_extmark(buf, ns, row, 0, {
    end_row = row + 1,
    hl_group = "NeoTreeHover",
    hl_eol = true,
    priority = 5000,
    strict = false,
    virt_text = { { "\u{E0B6}", "NeoTreeHoverCap" } },
    virt_text_pos = "overlay",
  })
  api.nvim_buf_set_extmark(buf, ns, row, 0, {
    virt_text = { { "\u{E0B4}", "NeoTreeHoverCap" } },
    virt_text_win_col = api.nvim_win_get_width(win) - 1,
    priority = 5001,
  })
end

-- the bar is the cursor, so hide the block while the tree has focus
local saved_guicursor
local function hide_cursor(hide)
  if hide and not saved_guicursor then
    saved_guicursor = vim.o.guicursor
    vim.o.guicursor = "a:block-NeoTreeHiddenCursor"
  elseif not hide and saved_guicursor then
    vim.o.guicursor, saved_guicursor = saved_guicursor, nil
  end
end

-- Window ---------------------------------------------------------------------------------------

local function is_file_window()
  local buf = api.nvim_get_current_buf()
  return vim.bo[buf].buftype == "" and api.nvim_win_get_config(0).relative == "" and exists(api.nvim_buf_get_name(buf))
end

--- Open the tree on the current file's directory, or close it.
function M.toggle()
  local state = tree_state()
  if renderer().window_exists(state) then return require("neo-tree.command").execute({ action = "close" }) end
  local file = is_file_window() and vim.fs.normalize(api.nvim_buf_get_name(0)) or nil
  if file and vim.fn.isdirectory(file) == 1 then file = nil end
  require("neo-tree.command").execute({
    action = "focus",
    source = "filesystem",
    position = "left",
    dir = file and vim.fs.dirname(file) or vim.fn.getcwd(),
    reveal_file = file,
    reveal_force_cwd = file ~= nil,
  })
end

function M.setup()
  local group = api.nvim_create_augroup("user_tree", { clear = true })

  api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "neo-tree",
    callback = function(args)
      local buf = args.buf
      vim.b[buf].snacks_scroll = false -- scroll at once, no animation
      for lhs, action in pairs({ y = M.yank, x = M.cut, d = M.trash, D = M.delete, ["<Tab>"] = false }) do
        vim.keymap.set("x", lhs, with_visual(action), { buffer = buf, nowait = true, silent = true })
      end
      api.nvim_create_autocmd({ "CursorMoved", "WinEnter", "BufEnter", "WinLeave", "WinResized" }, {
        group = group,
        buffer = buf,
        callback = function(ev)
          hide_cursor(ev.event ~= "WinLeave" and api.nvim_get_current_buf() == buf)
          vim.schedule(function()
            if package.loaded["neo-tree"] then M.paint(tree_state()) end
          end)
        end,
      })
      api.nvim_create_autocmd(
        { "CmdlineEnter", "BufLeave" },
        { group = group, buffer = buf, callback = function() hide_cursor(false) end }
      )
      api.nvim_create_autocmd("CmdlineLeave", {
        group = group,
        buffer = buf,
        callback = function()
          vim.schedule(function() hide_cursor(api.nvim_get_current_buf() == buf) end)
        end,
      })
    end,
  })
  api.nvim_create_autocmd("VimLeavePre", { group = group, callback = function() hide_cursor(false) end })

  -- keep an open tree on the file being edited
  api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = vim.schedule_wrap(function()
      if not is_file_window() then return end
      local state = tree_state()
      if not renderer().window_exists(state) or state.search_pattern then return end
      local file = vim.fs.normalize(api.nvim_buf_get_name(0))
      if vim.fn.isdirectory(file) == 1 then return end
      if state.tree and state.tree:get_node(file) then
        renderer().focus_node(state, file, true)
        M.paint(state)
      else
        cd(state, vim.fs.dirname(file), file)
      end
    end),
  })
end

return M
