-- Indent style
vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4

-- Run current file / tests
vim.keymap.set("n", "<leader>r", ":!python3 %<CR>", { buffer = true, desc = "Run current file (python3)" })
vim.keymap.set("n", "<leader>t", ":!pytest -q<CR>", { buffer = true, desc = "Run pytest -q" })

-- Formatting: uses conform.nvim (black + isort from your init.lua)
vim.b.disable_autoformat = false -- set true here to disable for Python
