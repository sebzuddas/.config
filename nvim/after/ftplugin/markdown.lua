-- Markdown defaults (buffer-local)

-- Editing feel
vim.opt_local.wrap = true      -- soft wrap long paragraphs
vim.opt_local.linebreak = true -- break at words, not mid-word
vim.opt_local.conceallevel = 2 -- hide markup like **bold**
vim.opt_local.spell = true
vim.opt_local.spelllang = "en" -- change to "en_gb"/"en_us" if you prefer
vim.opt_local.textwidth = 80   -- reflow width for gq
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.expandtab = true
vim.opt_local.colorcolumn = "" -- no column guide for prose

-- Make j/k move by screen lines when wrapped
vim.keymap.set("n", "j", "gj", { buffer = true, silent = true })
vim.keymap.set("n", "k", "gk", { buffer = true, silent = true })

-- Better formatting behaviour for lists/comments
vim.opt_local.formatoptions:append("t") -- auto-wrap text using 'textwidth'
vim.opt_local.formatoptions:append("n") -- recognize numbered lists
vim.opt_local.formatoptions:append("r") -- continue comments with Enter
vim.opt_local.formatoptions:append("o") -- ...and with 'o'/'O'

-- Toggle conceal quickly
vim.keymap.set("n", "<leader>uc", function()
  vim.wo.conceallevel = (vim.wo.conceallevel == 2) and 0 or 2
  vim.notify("Conceallevel: " .. vim.wo.conceallevel, vim.log.levels.INFO, { title = "Markdown" })
end, { buffer = true, desc = "Toggle conceal" })

-- Checkbox toggle: switches '- [ ]' <-> '- [x]' on the current line
vim.keymap.set("n", "<leader>tt", function()
  local l = vim.api.nvim_get_current_line()
  if l:match("%- %[%s%]") then
    l = l:gsub("%- %[%s%]", "- [x]", 1)
  elseif l:match("%- %[%x%]") or l:match("%- %[x%]") then
    l = l:gsub("%- %[%x%]", "- [ ]", 1):gsub("%- %[x%]", "- [ ]", 1)
  end
  vim.api.nvim_set_current_line(l)
end, { buffer = true, desc = "Toggle task checkbox" })

-- Quick preview (uses 'glow' CLI if installed; mac fallback to Marked 2)
vim.api.nvim_buf_create_user_command(0, "MdPreview", function()
  if vim.fn.executable("glow") == 1 then
    vim.cmd("!glow -p %")
  elseif vim.fn.executable("open") == 1 then
    vim.cmd([[!open -a "Marked 2" %]])
  else
    vim.notify("No preview tool found (install 'glow' or use a GUI viewer).", vim.log.levels.WARN)
  end
end, { desc = "Preview Markdown" })
vim.keymap.set("n", "<leader>mp", ":MdPreview<CR>", { buffer = true, desc = "Preview Markdown" })
