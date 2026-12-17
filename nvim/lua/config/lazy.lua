-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- If it returns a lazy.nvim spec, it is added to the plugin specs.
local spec = { { import = "plugins" }, { import = "system" } }
local private = vim.fn.stdpath("config") .. "/lua/private/init.lua"
if vim.fn.filereadable(private) == 1 then
  local private_spec = dofile(private)
  if private_spec then
    table.insert(spec, private_spec)
  end
end

-- Setup lazy.nvim
require("lazy").setup({
  spec = spec,
  checker = { enabled = false },
})
