-- Firefox-style tab bar: fixed-width tabs that shrink only when crowded, a
-- rounded "raised" active tab on a flat strip, eased width changes when buffers
-- open/close, and the active tab fades in.
-- Animations go through Snacks.animate, so <leader>ua turns them off too.

local MIN_TAB, MAX_TAB = 14, 28 -- tabs shrink from MAX_TAB as more open; below MIN_TAB the bar scrolls
local WIDTH_MS, FADE_MS = 180, 140

-- extra cells bufferline counts per tab beyond tab_size (separators, odd padding,
-- the close button); learned from its own measurements after each draw
local fx = { size = nil, selected = {}, overhead = 3 }

local function c() return require("themes.poimandres_darker").colors end

local function animate(id, from, to, ms, cb)
  if not (Snacks and Snacks.animate and Snacks.animate.enabled()) then return cb(to) end
  Snacks.animate(from, to, cb, { id = id, duration = { total = ms }, easing = "outCubic", fps = 120 })
end

---------------------------------------------------------------- width
local function listed_count()
  local n = 0
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then n = n + 1 end
  end
  return math.max(n, 1)
end

local function available_width()
  local w = vim.o.columns
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "neo-tree" and vim.api.nvim_win_get_position(win)[2] == 0 then
      w = w - vim.api.nvim_win_get_width(win) - 1
    end
  end
  return w
end

local function target_size()
  local fit = math.floor(available_width() / listed_count()) - fx.overhead
  return math.max(MIN_TAB, math.min(MAX_TAB, fit))
end

local function set_size(size)
  local cfg = require("bufferline.config").get()
  if not cfg then return end
  size = math.floor(size + 0.5)
  fx.size = size
  cfg.options.tab_size = size
  cfg.options.max_name_length = math.max(8, size - 8)
  vim.cmd.redrawtabline()
end

-- after a draw, check what bufferline actually measured; returns true if the overhead grew
local function learn_overhead()
  local over = 0
  for _, el in ipairs(require("bufferline.state").components or {}) do
    if el.length then over = math.max(over, el.length - (fx.size or 0)) end
  end
  if over > fx.overhead then
    fx.overhead = over
    return true
  end
end

local function resize(instant)
  local to = target_size()
  if fx.size == to then return end
  if instant or not fx.size then
    set_size(to)
    if learn_overhead() then set_size(target_size()) end
    return
  end
  animate("bufferline_width", fx.size, to, WIDTH_MS, function(v, ctx)
    set_size(v)
    if ctx and ctx.done and learn_overhead() then resize(true) end
  end)
end

---------------------------------------------------------------- active-tab fade
local function hex(n) return n and ("#%06x"):format(n) end

local function mix(a, b, t)
  local function ch(x, s) return tonumber(x:sub(s, s + 1), 16) end
  local out = "#"
  for _, s in ipairs({ 2, 4, 6 }) do
    out = out .. ("%02x"):format(math.floor(ch(a, s) + (ch(b, s) - ch(a, s)) * t + 0.5))
  end
  return out
end

-- remember the final look of every BufferLine*Selected group (icons included).
-- reset = true after a colorscheme change; otherwise only groups we haven't seen
-- yet are added, since the known ones may be mid-fade right now.
local function capture_selected(reset)
  if reset then fx.selected = {} end
  for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
    if not fx.selected[name] and name:match("^BufferLine.*Selected$") and not def.link then fx.selected[name] = def end
  end
end

local function paint_selected(t)
  local bg = c().bg
  for name, def in pairs(fx.selected) do
    local d = vim.deepcopy(def)
    if def.bg then d.bg = mix(bg, hex(def.bg), t) end
    if def.sp then d.sp = mix(bg, hex(def.sp), t) end
    -- the rounded caps are drawn in fg, so they fade with the tab body
    if def.fg and name:find("SeparatorSelected", 1, true) then d.fg = mix(bg, hex(def.fg), t) end
    vim.api.nvim_set_hl(0, name, d)
  end
end

local last_buf
local function fade_in()
  local buf = vim.api.nvim_get_current_buf()
  if buf == last_buf or not vim.bo[buf].buflisted then return end
  last_buf = buf
  capture_selected()
  animate("bufferline_fade", 0, 1, FADE_MS, paint_selected)
end

---------------------------------------------------------------- plugin
return {
  "akinsho/bufferline.nvim",
  version = "*",
  lazy = false, -- the tab bar is visible from startup
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    { "<Tab>", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
    { "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
    { "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", desc = "Close other buffers" },
    { "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Pin buffer" },
    { "<leader>bb", "<cmd>BufferLinePick<CR>", desc = "Pick buffer" },
    { "<leader>b<", "<cmd>BufferLineMovePrev<CR>", desc = "Move buffer left" },
    { "<leader>b>", "<cmd>BufferLineMoveNext<CR>", desc = "Move buffer right" },
  },
  config = function()
    local ok, bufferline = pcall(require, "bufferline")
    if not ok then return end

    local devicons = require("nvim-web-devicons")
    local col = c()
    vim.o.mousemoveevent = true -- lets the close button appear on hover

    -- "slant" is the only style where the active tab gets its own separator colours,
    -- so swap its glyphs for rounded caps (right cap, left cap)
    require("bufferline.constants").sep_chars.slant = { "", "" }

    local inactive = { fg = col.fg_dim, bg = col.bg }
    local active = { fg = col.white, bg = col.bg_highlight }
    local flat_sep = { fg = col.bg, bg = col.bg } -- invisible caps on inactive tabs

    bufferline.setup({
      options = {
        mode = "buffers",
        diagnostics = "nvim_lsp",
        separator_style = "slant", -- glyphs replaced with rounded caps above
        indicator = { style = "none" },
        always_show_bufferline = true,
        tab_size = MAX_TAB,
        truncate_names = true,
        show_buffer_close_icons = true,
        show_close_icon = false,
        buffer_close_icon = "󰅖",
        modified_icon = "●",
        hover = { enabled = true, delay = 60, reveal = { "close" } },

        diagnostics_indicator = function(_, _, diag)
          local ret = ""
          if diag.error then ret = ret .. " " .. diag.error .. " " end
          if diag.warning then ret = ret .. " " .. diag.warning end
          return vim.trim(ret)
        end,

        offsets = {
          {
            filetype = "neo-tree",
            text = "  Explorer",
            highlight = "NeoTreeOffsetTitle",
            text_align = "left",
            separator = false,
          },
        },

        get_element_icon = function(opts)
          local icon, hl = devicons.get_icon_by_filetype(opts.filetype)
          return icon, hl
        end,

        close_command = function(n) require("config.utils").close_buffer(n) end,
        right_mouse_command = function(n) require("config.utils").close_buffer(n) end,
      },
      highlights = {
        fill = { bg = col.bg },
        background = inactive,
        buffer_visible = { fg = col.fg, bg = col.bg },
        buffer_selected = vim.tbl_extend("force", active, { bold = true, italic = false }),
        close_button = inactive,
        close_button_visible = inactive,
        close_button_selected = vim.tbl_extend("force", active, { fg = col.fg }),
        separator = flat_sep,
        separator_visible = flat_sep,
        separator_selected = { fg = col.bg_highlight, bg = col.bg },
        indicator_selected = active,
        modified = { fg = col.yellow, bg = col.bg },
        modified_visible = { fg = col.yellow, bg = col.bg },
        modified_selected = vim.tbl_extend("force", active, { fg = col.yellow }),
        duplicate = { fg = col.fg_dim, bg = col.bg, italic = true },
        duplicate_visible = { fg = col.fg_dim, bg = col.bg, italic = true },
        duplicate_selected = vim.tbl_extend("force", active, { fg = col.fg, italic = true }),
        diagnostic_selected = active,
        error_selected = vim.tbl_extend("force", active, { fg = col.red }),
        error_diagnostic_selected = vim.tbl_extend("force", active, { fg = col.red }),
        warning_selected = vim.tbl_extend("force", active, { fg = col.yellow }),
        warning_diagnostic_selected = vim.tbl_extend("force", active, { fg = col.yellow }),
        pick_selected = vim.tbl_extend("force", active, { fg = col.red, bold = true }),
        pick = { fg = col.red, bg = col.bg, bold = true },
      },
    })

    local group = vim.api.nvim_create_augroup("BufferlineFx", { clear = true })
    vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufWipeout", "WinResized", "WinNew", "WinClosed" }, {
      group = group,
      callback = function()
        vim.schedule(function() resize(false) end)
      end,
    })
    vim.api.nvim_create_autocmd("VimResized", { group = group, callback = function() resize(true) end })
    vim.api.nvim_create_autocmd("BufEnter", { group = group, callback = function() vim.schedule(fade_in) end })
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = group,
      callback = function()
        vim.schedule(function() capture_selected(true) end)
      end,
    })
    -- bufferline puts a padding space right after each tab's left cap, drawn in the
    -- cap's colours (the bar background), which left a one-column gap inside the pill.
    -- Recolour that space with the tab body's group.
    local body =
      { [""] = "BufferLineBackground", Visible = "BufferLineBufferVisible", Selected = "BufferLineBufferSelected" }
    local render = _G.nvim_bufferline
    _G.nvim_bufferline = function()
      return (
        render():gsub(
          "(%%#BufferLineSeparator(%a*)#) ",
          function(cap, state) return body[state] and (cap .. "%#" .. body[state] .. "# ") or nil end
        )
      )
    end

    resize(true)
  end,
}
