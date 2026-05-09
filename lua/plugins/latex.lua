-- latex.lua
return {
    {
        "lervag/vimtex",
        ft = { "tex", "plaintex" },
        lazy = false,
        init = function()
            -- Use latexmk with automatic engine detection
            vim.g.vimtex_compiler_method = "latexmk"
            vim.g.vimtex_view_method = "zathura"
            vim.g.vimtex_quickfix_mode = 0
            vim.g.tex_flavor = "latex"

            -- Auto switch to xelatex for files with xepersian
            vim.api.nvim_create_autocmd("BufReadPost", {
                pattern = "*.tex",
                callback = function()
                    if vim.fn.search("\\usepackage{xepersian}", "nw") ~= 0 then
                        vim.b.vimtex_compiler_latexmk = {
                            options = { "-xelatex", "-synctex=1", "-interaction=nonstopmode" },
                        }
                    else
                        vim.b.vimtex_compiler_latexmk = nil -- fallback to latexmk auto-detect
                    end
                end,
            })

            -- Key mappings for convenience
            vim.keymap.set("n", "<leader>lc", ":VimtexCompile<CR>", { silent = true })
            vim.keymap.set("n", "<leader>lv", ":VimtexView<CR>", { silent = true })
            vim.keymap.set("n", "<leader>le", ":VimtexErrors<CR>", { silent = true })
            vim.keymap.set("n", "<leader>lt", ":VimtexTocToggle<CR>", { silent = true })
        end,
    },
}

