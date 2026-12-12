-- lua/plugins/lsp.lua: nvim-lspconfig, the collection of ready-made server settings.
--
-- Neovim itself speaks LSP (the Language Server Protocol: a separate program,
-- like lua-language-server, that understands a language and sends your editor
-- errors, completions, go-to-definition...). What Neovim lacks is the
-- knowledge of HOW to launch each server. nvim-lspconfig supplies that as
-- plain data files (lsp/<server>.lua: command, filetypes, project root).
--
-- It has nothing to lazy-load (it's just files on the runtimepath), so we
-- load it at startup. The real setup lives in lua/lsp.lua.
return {
  "neovim/nvim-lspconfig",
  lazy = false,
  -- Servers announce what they can do, and the editor announces what IT can
  -- do ("I can show snippets", ...) when they start. The completion plugin
  -- adds its abilities to that announcement, so it must be loaded first.
  dependencies = { "saghen/blink.cmp" },
  config = function()
    require("lsp")
  end,
}
