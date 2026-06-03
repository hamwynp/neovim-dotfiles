return {
  {
    "numToStr/Comment.nvim",
    opts = function()
      return {
        pre_hook = function()
          local ok, ts_comments = pcall(require, "ts-comments.comments")
          if ok then
            return ts_comments.get(vim.bo.filetype)
          end

          return vim.bo.commentstring
        end,
      }
    end,
  },
  {
    "folke/ts-comments.nvim",
    opts = {},
  },
}
