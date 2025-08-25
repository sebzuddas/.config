vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.conceallevel = 0 -- show quotes/braces clearly

-- JSON is noisy to autoformat on save sometimes; leave enabled, toggle with:
-- :let b:disable_autoformat = v:true
vim.b.disable_autoformat = false
