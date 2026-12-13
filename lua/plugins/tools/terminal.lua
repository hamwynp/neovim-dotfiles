local runner

-- Build the shell command for the current file; returns cmd, working directory
local function command_for(ft)
  local file = vim.fn.expand("%:p")
  local dir = vim.fn.expand("%:p:h")
  local f = vim.fn.shellescape(file)
  local out_dir = vim.fn.stdpath("cache") .. "/runner"
  vim.fn.mkdir(out_dir, "p")
  local out = vim.fn.shellescape(out_dir .. "/" .. vim.fn.expand("%:t:r"))
  local function compile(cc)
    return ("%s -g -Wall -I %s %s -o %s && %s"):format(cc, vim.fn.shellescape(dir), f, out, out)
  end

  local cmd = ({
    python = "python3 -u " .. f,
    javascript = "node " .. f,
    typescript = "node " .. f,
    java = "java " .. f,
    sh = "bash " .. f,
    bash = "bash " .. f,
    lua = "nvim -l " .. f,
  })[ft]
  if ft == "c" then
    cmd = compile("gcc")
  elseif ft == "cpp" then
    cmd = compile("g++")
  end
  return cmd, dir
end

local run_file
function run_file()
  local ft = vim.bo.filetype
  if ft == "tex" then return vim.cmd("TexCompile") end
  if vim.api.nvim_buf_get_name(0) == "" then
    -- unnamed buffer: ask where to save it, then run it if the new name has a runner
    return require("config.utils").save(function()
      if command_for(vim.bo.filetype) then run_file() end
    end)
  end
  local cmd, dir = command_for(ft)
  if not cmd then return vim.notify("No runner defined for " .. ft, vim.log.levels.WARN) end
  vim.cmd("silent update")
  if runner then runner:shutdown() end
  runner = require("toggleterm.terminal").Terminal:new({
    cmd = cmd,
    dir = dir,
    direction = "float",
    close_on_exit = false,
    hidden = true,
    on_open = function(term)
      vim.keymap.set({ "t", "n" }, "<A-s>", function() term:close() end, { buffer = term.bufnr, desc = "Close runner" })
    end,
  })
  runner:toggle()
end

return {
  "akinsho/toggleterm.nvim",
  lazy = false,
  keys = {
    { "<A-s>", run_file, desc = "Run current file" },
    { "<C-\\>", "<Esc><cmd>ToggleTerm<CR>", mode = "x", desc = "Toggle terminal" },
  },
  opts = {
    open_mapping = [[<C-\>]],
    direction = "float",
    float_opts = { border = "curved" },
  },
}
