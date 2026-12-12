-- init.lua: the entry point. Neovim runs this first, every time it starts.

-- The leader key is the prefix for your own shortcuts ("<leader>ff" = Space, f, f).
-- It must be set BEFORE any mapping that uses <leader>, or those mappings bind
-- to the old default (backslash) and silently never work.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Each require("x") loads lua/x.lua.
require("options") -- how the editor behaves
require("theme").setup({ transparent = true }) -- matugen colours (live-reloading)
require("statusline").setup() -- the bar at the bottom (needs the theme's palette)
require("keymaps") -- your shortcuts
require("autocmds") -- "when X happens, do Y"
require("lazy-setup") -- plugin manager; loads everything in lua/plugins/ (keep last)
