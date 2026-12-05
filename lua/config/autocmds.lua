local group = vim.api.nvim_create_augroup("user_config", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank() end,
})

-- Return to the last cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if
      vim.bo[args.buf].filetype ~= "gitcommit"
      and mark[1] > 0
      and mark[1] <= vim.api.nvim_buf_line_count(args.buf)
    then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Pick up files changed on disk (opencode, git, other tools)
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = group,
  callback = function()
    if vim.fn.getcmdwintype() == "" then vim.cmd("checktime") end
  end,
})

-- Keep splits even when the terminal is resized
vim.api.nvim_create_autocmd("VimResized", {
  group = group,
  callback = function()
    local tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. tab)
  end,
})

-- Close helper windows with plain q
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = {
    "help",
    "man",
    "qf",
    "checkhealth",
    "lspinfo",
    "notify",
    "startuptime",
    "dap-float",
    "neotest-output",
    "neotest-output-panel",
    "neotest-summary",
    "gitsigns-blame",
  },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.keymap.set("n", "q", function()
      vim.cmd("close")
      pcall(vim.api.nvim_buf_delete, args.buf, { force = true })
    end, { buffer = args.buf, silent = true, desc = "Close window" })
  end,
})

-- Prose: wrap and spell-check
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown", "text", "gitcommit", "tex" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- :w on a path whose folders don't exist yet creates them
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(args)
    if args.match:match("^%w%w+:[\\/][\\/]") then
      return -- oil://, scp://, ...
    end
    local file = vim.uv.fs_realpath(args.match) or args.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Don't save neo-tree / terminal windows into sessions (they restore as empty buffers)
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "PersistenceSavePre",
  callback = function()
    pcall(vim.cmd, "Neotree close")
    pcall(vim.cmd, "Trouble close")
  end,
})
