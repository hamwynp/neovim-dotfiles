-- Right-to-left (Persian, Arabic, Hebrew) display for terminals that can't do it themselves.
--
-- Lines with RTL text are drawn over with a joined, reordered, right-aligned version. Only the
-- picture changes: the buffer, yanks, searches and saved files keep the normal logical text.
-- The bidi algorithm and letter joining come from libfribidi.
--
-- If the terminal ever gets its own RTL support, turn this off (it would reorder twice).

local M = {}

local ffi = require("ffi")
local api = vim.api

ffi.cdef([[
  void fribidi_get_bidi_types(const uint32_t *str, int len, uint32_t *btypes);
  void fribidi_get_bracket_types(const uint32_t *str, int len, const uint32_t *types, uint32_t *btypes);
  signed char fribidi_get_par_embedding_levels_ex(const uint32_t *types, const uint32_t *brackets,
    int len, uint32_t *base_dir, signed char *levels);
  void fribidi_get_joining_types(const uint32_t *str, int len, uint8_t *jtypes);
  void fribidi_join_arabic(const uint32_t *types, int len, const signed char *levels, uint8_t *props);
  void fribidi_shape(uint32_t flags, const signed char *levels, int len, uint8_t *props, uint32_t *str);
  signed char fribidi_reorder_line(uint32_t flags, const uint32_t *types, int len, int off,
    uint32_t base_dir, signed char *levels, uint32_t *visual_str, int *map);
]])

local lib
local PAR_LTR, PAR_RTL = 0x110, 0x111
local SHAPE = 0x1 + 0x100 + 0x200 -- mirror brackets, joined forms, lam-alef ligature
local REORDER = 0x2 -- keep combining marks after their letter

local ns = api.nvim_create_namespace("user_bidi")
local filetypes = { markdown = true, text = true, gitcommit = true }
-- Hebrew, Arabic and their presentation forms, as UTF-8 lead bytes
local RTL_PATTERN = "[\214-\223\224]" -- narrowed by is_rtl() below

local function is_rtl(cp)
  return (cp >= 0x5D0 and cp <= 0x5F4)
    or (cp >= 0x620 and cp <= 0x64A)
    or (cp >= 0x66E and cp <= 0x6D5)
    or (cp >= 0x6EE and cp <= 0x6EF)
    or (cp >= 0x6FA and cp <= 0x8C7)
    or (cp >= 0xFB1D and cp <= 0xFDFF)
    or (cp >= 0xFE70 and cp <= 0xFEFC)
end

local function is_ltr(cp) return (cp >= 65 and cp <= 90) or (cp >= 97 and cp <= 122) end

-- Zero-width characters that only matter to the shaping step
local function is_invisible(cp)
  return (cp >= 0x200B and cp <= 0x200F)
    or (cp >= 0x202A and cp <= 0x202E)
    or (cp >= 0x2066 and cp <= 0x2069)
    or cp == 0xFEFF
end

--- Split a string into { cp, byte (0-based), stop } items.
local function decode(line)
  local items = {}
  local starts = vim.str_utf_pos(line)
  for i, s in ipairs(starts) do
    local stop = (starts[i + 1] or #line + 1) - 1
    local cp = vim.fn.char2nr(line:sub(s, stop), true)
    items[i] = { cp = cp == 9 and 32 or cp, byte = s - 1, stop = stop }
  end
  return items
end

local function has_rtl(line)
  if not line:find(RTL_PATTERN) and not line:find("\239[\172-\187]") then return false end
  for _, s in ipairs(vim.str_utf_pos(line)) do
    local b = line:byte(s)
    if b >= 0xD6 and is_rtl(vim.fn.char2nr(line:sub(s, s + 3), true)) then return true end
  end
  return false
end

--- Right-to-left if it starts that way, or if most of its letters are.
local function direction(items)
  local first, rtl, ltr = nil, 0, 0
  for _, it in ipairs(items) do
    if is_rtl(it.cp) then
      first, rtl = first or "rtl", rtl + 1
    elseif is_ltr(it.cp) and not it.code then
      first, ltr = first or "ltr", ltr + 1
    end
  end
  return (first == "rtl" or rtl > ltr) and PAR_RTL or PAR_LTR
end

--- Run fribidi over the items. Fills in .ch / .width and returns a function that gives the
--- visual order of any slice.
local function shape(items, base)
  local n = #items
  local str = ffi.new("uint32_t[?]", n)
  local types = ffi.new("uint32_t[?]", n)
  local brackets = ffi.new("uint32_t[?]", n)
  local levels = ffi.new("signed char[?]", n)
  local props = ffi.new("uint8_t[?]", n)
  local dir = ffi.new("uint32_t[1]", base)
  for i, it in ipairs(items) do
    str[i - 1] = it.cp
  end
  lib.fribidi_get_bidi_types(str, n, types)
  lib.fribidi_get_bracket_types(str, n, types, brackets)
  lib.fribidi_get_par_embedding_levels_ex(types, brackets, n, dir, levels)
  lib.fribidi_get_joining_types(str, n, props)
  lib.fribidi_join_arabic(types, n, levels, props)
  lib.fribidi_shape(SHAPE, levels, n, props, str)

  for i, it in ipairs(items) do
    local cp = str[i - 1]
    if is_invisible(cp) then
      it.ch, it.width = "", 0
    else
      it.ch = vim.fn.nr2char(cp, true)
      it.width = api.nvim_strwidth(it.ch)
    end
  end

  return function(from, to) -- 1-based, inclusive
    local map = ffi.new("int[?]", n)
    for i = 0, n - 1 do
      map[i] = i
    end
    -- reorder_line resets trailing blanks in `levels`, so hand it a copy
    local lv = ffi.new("signed char[?]", n)
    ffi.copy(lv, levels, n)
    lib.fribidi_reorder_line(REORDER, types, to - from + 1, from - 1, dir[0], lv, nil, map)
    local out = {}
    for i = from - 1, to - 1 do
      out[#out + 1] = items[map[i] + 1]
    end
    return out
  end
end

--- Break items into rows. `cap(k)` is the room in row k. `mode`: "space", "breakat" or "hard".
local function wrap(items, cap, mode)
  local rows, from, used, brk = {}, 1, 0, nil
  local breakat = mode == "breakat" and vim.o.breakat or " "
  local i = 1
  while i <= #items do
    local it = items[i]
    local hangs = it.cp == 32 and not it.cursor -- a blank at the edge may stick out
    if used + it.width > cap(#rows + 1) and not hangs and i > from then
      local stop = (mode ~= "hard" and brk) or i - 1
      rows[#rows + 1] = { from, stop }
      from, used, brk, i = stop + 1, 0, nil, stop + 1
    else
      used = used + it.width
      if it.cp < 128 and breakat:find(string.char(it.cp), 1, true) then brk = i end
      i = i + 1
    end
  end
  rows[#rows + 1] = { from, #items }
  return rows
end

--- Treesitter highlight groups and concealed bytes for one line.
local function captures(buf, row, line)
  local hls, concealed, code = {}, {}, false
  local active = vim.treesitter.highlighter.active[buf]
  if not active then return hls, concealed, code end
  active.tree:for_each_tree(function(tree, ltree)
    local root = tree:root()
    local r1, _, r2 = root:range()
    if row < r1 or row > r2 then return end
    local lang = ltree:lang()
    if lang ~= "markdown" and lang ~= "markdown_inline" then return end
    local query = vim.treesitter.query.get(lang, "highlights")
    if not query then return end
    for id, node, meta in query:iter_captures(root, buf, row, row + 1) do
      local sr, sc, er, ec = node:range()
      if sr <= row and (er > row or (er == row and ec > 0)) then
        local from = sr == row and sc or 0
        local to = er == row and ec or #line
        local name = query.captures[id]
        local conceal = meta.conceal or (meta[id] and meta[id].conceal)
        if conceal then
          for b = from, to - 1 do
            concealed[b] = true
          end
        end
        if name:sub(1, 1) ~= "_" and not name:find("spell") and name ~= "conceal" then
          local inline_code = lang == "markdown_inline" and name == "markup.raw"
          for b = from, to - 1 do
            hls[b] = hls[b] or {}
            table.insert(hls[b], "@" .. name .. "." .. lang)
            if inline_code then
              hls[b].code = true
              table.insert(hls[b], "RenderMarkdownCodeInline")
            end
          end
        end
      end
    end
  end)
  local ok, node =
    pcall(vim.treesitter.get_node, { bufnr = buf, pos = { row, 0 }, lang = "markdown", ignore_injections = true })
  while ok and node do
    if node:type() == "fenced_code_block" then code = true end
    node = node:parent()
  end
  return hls, concealed, code
end

--- Byte range of the visual selection on this line, or nil.
local function selection(row, line)
  local mode = api.nvim_get_mode().mode:sub(1, 1)
  if mode ~= "v" and mode ~= "V" then return end
  local a, b = vim.fn.getpos("v"), vim.fn.getpos(".")
  if a[2] > b[2] or (a[2] == b[2] and a[3] > b[3]) then
    a, b = b, a
  end
  if row + 1 < a[2] or row + 1 > b[2] then return end
  if mode == "V" then return 0, #line end
  return row + 1 == a[2] and a[3] - 1 or 0, row + 1 == b[2] and b[3] - 1 or #line
end

local function search_hits(line)
  local hits = {}
  if vim.v.hlsearch ~= 1 or not vim.o.hlsearch then return hits end
  local pat = vim.fn.getreg("/")
  if pat == "" then return hits end
  if vim.o.smartcase and pat:find("%u") then pat = "\\C" .. pat end
  local ok, re = pcall(vim.regex, pat)
  if not ok then return hits end
  local at = 0
  while at < #line do
    local s, e = re:match_str(line:sub(at + 1))
    if not s or e == s then break end
    for b = at + s, at + e - 1 do
      hits[b] = true
    end
    at = at + e
  end
  return hits
end

local function chunks(visual, base_hl)
  local out, last = {}, nil
  for _, it in ipairs(visual) do
    if it.ch ~= "" then
      local hl = vim.list_extend(vim.list_extend({}, base_hl), it.hl or {})
      local key = table.concat(hl, ",")
      if key == last then
        out[#out][1] = out[#out][1] .. it.ch
      else
        out[#out + 1], last = { it.ch, hl }, key
      end
    end
  end
  return out
end

local function total_width(visual)
  local w = 0
  for _, it in ipairs(visual) do
    w = w + it.width
  end
  return w
end

local function overlay(buf, row, col, text)
  api.nvim_buf_set_extmark(buf, ns, row, col, {
    virt_text = text,
    virt_text_pos = "overlay",
    hl_mode = "replace",
    priority = 20000,
    ephemeral = true,
  })
end

--- Table rows and code keep their layout: each stretch is reordered where it stands.
local function draw_in_place(buf, row, items, base_hl, code)
  local from = 1
  local bar = code and -1 or 124 -- "|" only separates cells in tables
  while from <= #items do
    while items[from] and (items[from].cp == bar or items[from].cp == 32) do
      from = from + 1
    end
    local to = from
    while items[to + 1] and items[to + 1].cp ~= bar do
      to = to + 1
    end
    local stop = to
    while stop > from and items[stop].cp == 32 do
      stop = stop - 1
    end
    local part, any = {}, false
    for i = from, math.min(stop, #items) do
      if not items[i].hidden then
        part[#part + 1] = items[i]
        any = any or is_rtl(items[i].cp)
      end
    end
    if any then
      local raw = 0
      for _, it in ipairs(part) do
        if not is_invisible(it.cp) then raw = raw + api.nvim_strwidth(vim.fn.nr2char(it.cp, true)) end
      end
      local base = code and PAR_LTR or direction(part)
      local visual = shape(part, base)(1, #part)
      local text = chunks(visual, base_hl)
      local pad = raw - total_width(visual) -- lam-alef takes one cell instead of two
      if pad > 0 then
        local blank = { (" "):rep(pad), base_hl }
        if base == PAR_RTL then
          table.insert(text, 1, blank)
        else
          table.insert(text, blank)
        end
      end
      overlay(buf, row, part[1].byte, text)
    end
    from = to + 1
  end
end

local function enabled(buf)
  local flag = vim.b[buf].bidi
  if flag ~= nil then return flag end
  return vim.g.bidi ~= false and vim.bo[buf].buftype == "" and filetypes[vim.bo[buf].filetype] == true
end

local function mark_cursor(items, col, insert)
  local hl = insert and "BidiCursorInsert" or "BidiCursor"
  for i, it in ipairs(items) do
    if col >= it.byte and col < it.stop then
      -- land on something visible: a ZWNJ or the lam of a lam-alef shows on the next letter,
      -- a combining mark on the one before
      local j = i
      while items[j] and items[j].width == 0 do
        j = j + (items[j].ch == "" and 1 or -1)
      end
      it = items[j] or it
      it.hl = vim.list_extend(vim.list_extend({}, it.hl or {}), { hl })
      it.cursor = true
      return
    end
  end
end

--- First byte of every screen row of a wrapped line. virtcol() ignores concealed text when it
--- wraps, nvim_win_text_height() doesn't, so search with that.
local function row_starts(win, row, items)
  local function height(i)
    local vcol = i and vim.fn.virtcol({ row + 1, items[i].byte + 1 }, false, win) or nil
    local h = api.nvim_win_text_height(win, { start_row = row, end_row = row, end_vcol = vcol })
    return h.all - h.fill
  end
  local starts, from = { 0 }, 1
  for k = 2, height(#items) do
    local lo, hi = from, #items
    while lo < hi do
      local mid = math.floor((lo + hi) / 2)
      if height(mid) >= k then
        hi = mid
      else
        lo = mid + 1
      end
    end
    starts[k], from = items[lo].byte, lo
  end
  return starts
end

local function draw_line(win, buf, row)
  local line = api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
  if not line or not has_rtl(line) then return end

  local is_current = win == api.nvim_get_current_win()
  local cursor = api.nvim_win_get_cursor(win)
  local on_cursor = is_current and cursor[1] == row + 1
  local insert = api.nvim_get_mode().mode:find("^[iR]") ~= nil
  local hls, concealed, code = captures(buf, row, line)
  local hits = search_hits(line)
  local sel_from, sel_to
  if is_current then
    sel_from, sel_to = selection(row, line)
  end
  -- the cursor line shows its markup, so it can be edited
  local conceal = vim.wo[win].conceallevel > 0 and not on_cursor

  local base_hl = { "Normal" }
  local markdown = vim.bo[buf].filetype == "markdown" and not code
  local marks = markdown and line:match("^%s*(#+)%s")
  if marks and #marks <= 6 then table.insert(base_hl, "RenderMarkdownH" .. #marks .. "Bg") end
  if on_cursor and vim.wo[win].cursorline then table.insert(base_hl, "CursorLine") end

  local items = decode(line)
  for _, it in ipairs(items) do
    local b = it.byte
    local hl = hls[b]
    it.code = hl and hl.code
    it.hl = vim.list_extend({}, hl or {})
    it.hidden = conceal and concealed[b]
    if hits[b] then table.insert(it.hl, "Search") end
    if sel_from and b >= sel_from and b <= sel_to then table.insert(it.hl, "Visual") end
  end

  local table_row = markdown and line:find("^%s*|") ~= nil
  if code or table_row then
    if on_cursor then
      -- cells are drawn in place, so the cursor has to be painted in the right one
      mark_cursor(items, cursor[2], insert)
    end
    return draw_in_place(buf, row, items, base_hl, code)
  end

  -- tidy the markers the way render-markdown does on other lines
  if conceal and markdown then
    if marks then
      local _, stop = line:find("^%s*#+%s+")
      for _, it in ipairs(items) do
        it.hidden = it.hidden or it.byte < stop
      end
    end
    local _, bullet = line:find("^%s*[-*+]%s")
    local _, quote = line:find("^%s*>")
    for _, it in ipairs(items) do
      if bullet and it.byte == bullet - 2 then
        it.cp, it.hl, it.hidden = 0x2022, { "RenderMarkdownBullet" }, false
      elseif quote and it.byte == quote - 1 then
        it.cp, it.hl, it.hidden = 0x258B, { "RenderMarkdownQuote" }, false
      end
    end
  end

  local shown = vim.tbl_filter(function(it) return not it.hidden end, items)
  if #shown == 0 then return end
  local base = direction(shown)
  if on_cursor and cursor[2] >= #line then
    shown[#shown + 1] = { cp = 0xA0, byte = #line, stop = #line + 1 } -- the cell after the last letter
  end
  local visual_of = shape(shown, base)
  if on_cursor then mark_cursor(shown, cursor[2], insert) end

  -- where nvim itself breaks the line
  local width = api.nvim_win_get_width(win) - vim.fn.getwininfo(win)[1].textoff
  if width < 2 then return end
  local starts, indent = { 0 }, 0
  if vim.wo[win].wrap then
    starts = row_starts(win, row, items)
    if vim.wo[win].breakindent then
      indent = math.min(api.nvim_strwidth(line:match("^%s*")), math.max(width - 20, 0))
    end
  end
  local function cap(k) return k == 1 and width or width - indent end

  local rows
  for _, mode in ipairs({ "space", "breakat", "hard" }) do
    rows = wrap(shown, cap, mode)
    if #rows <= #starts then break end
  end

  for k, col in ipairs(starts) do
    local text, used = {}, 0
    if rows[k] and rows[k][1] <= rows[k][2] then
      local from, to = rows[k][1], rows[k][2]
      while to > from and shown[to].cp == 32 and not shown[to].cursor do
        to = to - 1
      end
      local visual = visual_of(from, to)
      text, used = chunks(visual, base_hl), total_width(visual)
      -- without 'wrap', keep the start of the sentence (its right end) on screen
      while base == PAR_RTL and used > cap(k) and #visual > 0 do
        used = used - table.remove(visual, 1).width
        text = chunks(visual, base_hl)
      end
    end
    local pad = math.max(cap(k) - used, 0)
    if pad > 0 then
      local blank = { (" "):rep(pad), base_hl }
      if base == PAR_RTL then
        table.insert(text, 1, blank)
      else
        table.insert(text, blank)
      end
    end
    overlay(buf, row, col, text)
  end
end

-- The terminal cursor sits at the logical column, which is the wrong place on a reordered line.
-- There it is hidden, and draw_line paints one on the right letter instead.
local saved_guicursor
local function update_cursor(force_show)
  local hide = false
  if not force_show and enabled(api.nvim_get_current_buf()) then
    local mode = api.nvim_get_mode().mode:sub(1, 1)
    hide = mode ~= "c" and mode ~= "t" and mode ~= "r" and has_rtl(api.nvim_get_current_line())
  end
  if hide and not saved_guicursor then
    saved_guicursor = vim.o.guicursor
    vim.o.guicursor = "a:block-BidiCursorHidden"
  elseif not hide and saved_guicursor then
    vim.o.guicursor, saved_guicursor = saved_guicursor, nil
  end
end

local function set_highlights()
  api.nvim_set_hl(0, "BidiCursorHidden", { blend = 100, nocombine = true })
  api.nvim_set_hl(0, "BidiCursor", { link = "Cursor", default = true })
  api.nvim_set_hl(0, "BidiCursorInsert", { link = "IncSearch", default = true })
end

local function redraw() api.nvim__redraw({ win = 0, valid = false }) end

--- Turn RTL display on or off for the current buffer.
function M.set(state)
  vim.b.bidi = state
  update_cursor()
  redraw()
end

function M.get() return enabled(api.nvim_get_current_buf()) end

function M.setup()
  local ok
  ok, lib = pcall(ffi.load, "libfribidi.so.0")
  if not ok then return end

  set_highlights()
  local group = api.nvim_create_augroup("user_bidi", { clear = true })
  api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_highlights })

  local warned = false
  api.nvim_set_decoration_provider(ns, {
    on_win = function(_, _, buf) return enabled(buf) end,
    on_line = function(_, win, buf, row)
      local drawn, err = pcall(draw_line, win, buf, row)
      if not drawn and not warned then
        warned = true
        vim.schedule(function() vim.notify("bidi: " .. err, vim.log.levels.ERROR) end)
      end
    end,
  })

  local last_row, was_visual = nil, false
  api.nvim_create_autocmd(
    { "CursorMoved", "CursorMovedI", "ModeChanged", "BufEnter", "WinEnter", "TextChanged", "TextChangedI" },
    {
      group = group,
      callback = function()
        update_cursor()
        local buf = api.nvim_get_current_buf()
        if not enabled(buf) then return end
        local row = api.nvim_win_get_cursor(0)[1] - 1
        local visual = api.nvim_get_mode().mode:find("^[vV]") ~= nil
        if visual or was_visual then
          redraw()
        else
          for _, r in ipairs({ row, last_row }) do
            if r < api.nvim_buf_line_count(buf) then api.nvim__redraw({ buf = buf, range = { r, r + 1 } }) end
          end
        end
        last_row, was_visual = row, visual
      end,
    }
  )
  api.nvim_create_autocmd({ "CmdlineEnter", "WinLeave", "BufLeave", "VimLeavePre" }, {
    group = group,
    callback = function() update_cursor(true) end,
  })
  api.nvim_create_autocmd("CmdlineLeave", {
    group = group,
    callback = function() vim.schedule(update_cursor) end,
  })
end

return M
