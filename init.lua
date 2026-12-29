if vim.loader then
  vim.loader.enable()
end

-- Leader keys must be set before lazy.nvim loads plugins.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.lazy")
require("config.keymaps")
require("config.autocmds")
if vim.g.neovide then
  require("config.neovide")
end

-- Apply the existing custom theme after lazy.nvim so plugin highlight groups
-- are auto-detected cleanly.
local ok = pcall(vim.cmd.colorscheme, "cryptnight-neutral")
if not ok then
  vim.cmd.colorscheme("habamax")
end
