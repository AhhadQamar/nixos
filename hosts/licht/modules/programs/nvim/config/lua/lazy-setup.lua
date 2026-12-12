-- lua/lazy-setup.lua: installs and starts lazy.nvim, the plugin manager.
--
-- Plugins live in lua/plugins/*.lua. Each file returns a "spec": a table that
-- says which plugin, and how/when to load it. lazy.nvim reads them all,
-- downloads what's missing into ~/.local/share/nvim/lazy/, and loads them.
--
-- Commands: :Lazy (UI: install, update, clean, profile), :Lazy sync (update
-- everything), :Lazy restore (go back to the versions in lazy-lock.json).
--
-- lazy-lock.json records the exact commit of every plugin. It's created next
-- to this config, which is inside your git repo: commit it, and your plugins
-- become reproducible, the same idea as flake.lock for Nix.

-- Bootstrap: lazy.nvim can't install itself, so clone it by hand the first time.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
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
-- rtp = "runtimepath": the list of folders Neovim searches for Lua modules,
-- plugins, etc. Putting lazy.nvim on it makes require("lazy") work.
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- "import" = load every file in lua/plugins/ as a spec.
  spec = { { import = "plugins" } },

  -- While installing missing plugins at startup, lazy briefly applies a
  -- fallback colourscheme (habamax). That would overwrite our theme, so
  -- give it an empty list.
  install = { colorscheme = {} },

  -- By default lazy shows a notification every time you save a plugin file.
  change_detection = { notify = false },

  ui = { border = "rounded" },
})
