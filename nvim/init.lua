-- =========================
-- Minimal, modern Neovim starter (Lua)
-- =========================

-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic options
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartcase = true
vim.opt.ignorecase = true
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Make sure syntax & filetypes are ON so colors actually apply
vim.cmd([[
  syntax enable
  filetype plugin indent on
]])

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

  -- Essentials
  "nvim-lua/plenary.nvim",
  { "nvim-telescope/telescope.nvim",            branch = "0.1.x" },
  { "nvim-telescope/telescope-fzf-native.nvim", build = "make",     cond = vim.fn.executable("make") == 1 },

  -- Treesitter
  { "nvim-treesitter/nvim-treesitter",          build = ":TSUpdate" },

  -- LSP + tooling
  "neovim/nvim-lspconfig",
  { "williamboman/mason.nvim", build = ":MasonUpdate" },
  "williamboman/mason-lspconfig.nvim",

  -- Completion & snippets
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-buffer",
  "hrsh7th/cmp-path",
  "L3MON4D3/LuaSnip",
  "saadparwaiz1/cmp_luasnip",
  "rafamadriz/friendly-snippets",

  -- Formatting
  "stevearc/conform.nvim",

  -- Explorer / UI / DX
  "nvim-tree/nvim-tree.lua",
  -- (no devicons to avoid Nerd Font requirement)
  "nvim-lualine/lualine.nvim",
  "lewis6991/gitsigns.nvim",
  "numToStr/Comment.nvim",
  "windwp/nvim-autopairs",
  "folke/which-key.nvim",
}, {
  ui = { border = "rounded" },
})

-- Built-in colorscheme (change to "default" if you prefer the classic look)
vim.cmd.colorscheme("default")

-- Telescope keymaps
local tb = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", tb.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", tb.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", tb.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", tb.help_tags, { desc = "Help tags" })

-- Nvim-tree (icons off to keep it clean)
require("nvim-tree").setup({
  renderer = {
    icons = { show = { file = false, folder = false, folder_arrow = false } },
  },
})
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "File explorer" })

-- Statusline (no icons; auto theme)
require("lualine").setup({
  options = {
    theme = "auto",
    icons_enabled = false,
  },
})

-- Git signs
require("gitsigns").setup()

-- Comments & autopairs & which-key
require("Comment").setup()
require("nvim-autopairs").setup()
require("which-key").setup()

-- Treesitter
require("nvim-treesitter.configs").setup({
  ensure_installed = { "lua", "vim", "vimdoc", "bash", "json", "yaml", "markdown", "regex", "python", "rust", "cpp", "c" },
  highlight = {
    enable = true,
    -- Keep regex highlighting until parsers are installed so you see colors immediately
    additional_vim_regex_highlighting = true,
  },
  indent = { enable = true },
})

-- Mason (manages external LSPs/formatters)
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = {
    "pyright",       -- Python
    "rust_analyzer", -- Rust
    "clangd",        -- C/C++
    "omnisharp",     -- C#
    "jsonls",        -- JSON
    "yamlls",        -- YAML
    "lua_ls",        -- Lua (for editing this config)
  },
  automatic_installation = true,
})

-- LSP on_attach (keymaps per buffer)
local on_attach = function(_, bufnr)
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end
  map("n", "gd", vim.lsp.buf.definition, "Goto definition")
  map("n", "gr", vim.lsp.buf.references, "References")
  map("n", "gi", vim.lsp.buf.implementation, "Implementation")
  map("n", "K", vim.lsp.buf.hover, "Hover")
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
  map("n", "[d", vim.diagnostic.goto_prev, "Prev diagnostic")
  map("n", "]d", vim.diagnostic.goto_next, "Next diagnostic")
end

-- nvim-cmp (completion)
local cmp = require("cmp")
local luasnip = require("luasnip")
require("luasnip.loaders.from_vscode").lazy_load() -- friendly-snippets

cmp.setup({
  snippet = {
    expand = function(args) luasnip.lsp_expand(args.body) end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<C-Space>"] = cmp.mapping.complete(),
  }),
  sources = {
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
  },
})

-- Connect LSP -> cmp
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- LSP servers setup
local lspconfig = require("lspconfig")
local servers = { "pyright", "rust_analyzer", "clangd", "omnisharp", "jsonls", "yamlls", "lua_ls" }
for _, s in ipairs(servers) do
  local opts = { on_attach = on_attach, capabilities = capabilities }
  if s == "lua_ls" then
    opts.settings = { Lua = { diagnostics = { globals = { "vim" } } } }
  end
  if s == "omnisharp" then
    opts.enable_editorconfig_support = true
  end
  lspconfig[s].setup(opts)
end

-- Formatting with conform.nvim (runs external formatters)
require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "isort", "black" },
    rust = { "rustfmt" },
    cpp = { "clang_format" },
    c = { "clang_format" },
    json = { "jq" },      -- or "prettier"
    yaml = { "yamlfmt" }, -- or "prettier"
    markdown = { "prettier" },
  },
  format_on_save = { timeout_ms = 3000, lsp_fallback = true },
})
vim.keymap.set("n", "<leader>f", function()
  require("conform").format({ async = true })
end, { desc = "Format buffer" })

-- Diagnostics look & feel
vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●" },
  float = { border = "rounded" },
})

-- Quick utils
vim.keymap.set("n", "<leader>qq", "<cmd>qa!<cr>", { desc = "Quit all" })
vim.keymap.set("n", "<leader>ws", "<cmd>set wrap!<cr>", { desc = "Toggle wrap" })
