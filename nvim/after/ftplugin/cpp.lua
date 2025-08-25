-- ~/.config/nvim/after/ftplugin/cpp.lua
-- CMake + clangd helpers that always run from the project root (folder with CMakeLists.txt)

-- Indentation
vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2

-- --- utils ---
local function bufdir()
  return vim.fs.dirname(vim.api.nvim_buf_get_name(0))
end

local function project_root()
  -- find the nearest CMakeLists.txt upwards from the buffer's dir
  local cmake = vim.fs.find("CMakeLists.txt", { upward = true, path = bufdir() })[1]
  return cmake and vim.fs.dirname(cmake) or vim.fn.getcwd()
end

local function has(cmd) return vim.fn.executable(cmd) == 1 end
local function esc(p) return vim.fn.shellescape(p) end

local function sh(cmd)
  vim.cmd("!" .. cmd)
end

-- --- actions ---
local function cmake_configure()
  local root = project_root()
  if vim.fn.filereadable(root .. "/CMakeLists.txt") == 0 then
    vim.notify("No CMakeLists.txt found (cwd: " .. root .. ")", vim.log.levels.WARN)
    return
  end
  local build = root .. "/build"
  local gen = has("ninja") and " -G Ninja" or ""
  sh("cmake -S " .. esc(root) .. " -B " .. esc(build) .. gen ..
    " -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON")
  -- link compile_commands.json for clangd
  sh("ln -sf " .. esc(build .. "/compile_commands.json") .. " " .. esc(root .. "/compile_commands.json"))
  vim.notify("Configured: " .. root .. " (build dir: " .. build .. ")", vim.log.levels.INFO)
end

local function cmake_build()
  local build = project_root() .. "/build"
  sh("cmake --build " .. esc(build))
end

local function cmake_test()
  local root  = project_root()
  local build = root .. "/build"
  local exe   = build .. "/" .. vim.fn.fnamemodify(root, ":t") -- folder name binary (Exercism)
  if vim.fn.executable(exe) == 1 then
    sh(esc(exe) .. " -r compact")
  else
    sh("ctest --test-dir " .. esc(build) .. " --output-on-failure")
  end
end

local function cmake_clean()
  local root  = project_root()
  local build = root .. "/build"
  sh("rm -rf " .. esc(build) .. " " .. esc(root .. "/compile_commands.json"))
  vim.notify("Cleaned: " .. build, vim.log.levels.INFO)
end

-- --- user commands ---
vim.api.nvim_buf_create_user_command(0, "CppSetup", cmake_configure, {})
vim.api.nvim_buf_create_user_command(0, "CppBuild", cmake_build, {})
vim.api.nvim_buf_create_user_command(0, "CppTest", cmake_test, {})
vim.api.nvim_buf_create_user_command(0, "CppClean", cmake_clean, {})
vim.api.nvim_buf_create_user_command(0, "CppRoot", function() print(project_root()) end, {})

-- --- keymaps (buffer-local) ---
local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { buffer = true, silent = true, desc = desc })
end
map("<leader>cc", ":CppSetup<CR>", "CMake configure (Debug + compile_commands)")
map("<leader>cb", ":CppBuild<CR>", "CMake build")
map("<leader>ct", ":CppTest<CR>", "Run tests (binary or ctest)")
map("<leader>cr", ":!clang++ -std=c++20 -O2 % -o /tmp/a.out && /tmp/a.out<CR>", "Compile & run current file")
map("<leader>sh", function()
  if vim.lsp.get_clients({ name = "clangd", bufnr = 0 })[1] then
    vim.cmd("ClangdSwitchSourceHeader")
  else
    local alt = vim.fn.expand("%:r")
    for _, ext in ipairs({ ".hpp", ".hh", ".h", ".cpp", ".cc", ".cxx" }) do
      local cand = alt .. ext
      if vim.fn.filereadable(cand) == 1 then
        vim.cmd("edit " .. cand); return
      end
    end
    vim.notify("No header/source pair found", vim.log.levels.WARN)
  end
end, "Switch header/source")

-- Optional: quick cd to project root (tab-local)
map("<leader>cd", function() vim.cmd("tcd " .. vim.fn.fnameescape(project_root())) end, "cd to project root")

-- Gentle hint if not configured yet
if vim.fn.filereadable(project_root() .. "/CMakeLists.txt") == 1
    and vim.fn.filereadable(project_root() .. "/compile_commands.json") == 0 then
  vim.schedule(function()
    vim.notify("C++: run :CppSetup (or <leader>cc) to configure this project", vim.log.levels.INFO)
  end)
end

-- format-on-save flag used by your formatter (conform)
vim.b.disable_autoformat = false
