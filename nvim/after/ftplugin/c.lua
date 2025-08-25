vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2

-- Simple CMake workflow (configure/build/test)
vim.keymap.set("n", "<leader>cc", ":!cmake -S . -B build -G Ninja -DCMAKE_C_COMPILER=clang<CR>",
  { buffer = true, desc = "CMake configure (C)" })
vim.keymap.set("n", "<leader>cb", ":!cmake --build build<CR>",
  { buffer = true, desc = "CMake build" })
vim.keymap.set("n", "<leader>ct", ":!ctest --test-dir build --output-on-failure<CR>",
  { buffer = true, desc = "CMake test" })

vim.b.disable_autoformat = false
