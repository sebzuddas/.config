vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4

vim.keymap.set("n", "<leader>b", ":!dotnet build<CR>", { buffer = true, desc = "dotnet build" })
vim.keymap.set("n", "<leader>r", ":!dotnet run<CR>", { buffer = true, desc = "dotnet run" })
vim.keymap.set("n", "<leader>t", ":!dotnet test -v q<CR>", { buffer = true, desc = "dotnet test -q" })

vim.b.disable_autoformat = false
