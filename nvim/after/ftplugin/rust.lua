-- Indent (rustfmt enforces style, these just match it)
vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4

-- Cargo helpers
vim.keymap.set("n", "<leader>r", ":!cargo run<CR>", { buffer = true, desc = "cargo run" })
vim.keymap.set("n", "<leader>t", ":!cargo test -q<CR>", { buffer = true, desc = "cargo test -q" })
vim.keymap.set("n", "<leader>b", ":!cargo build<CR>", { buffer = true, desc = "cargo build" })

-- Autoformat on save stays enabled (rustfmt via conform)
vim.b.disable_autoformat = false
