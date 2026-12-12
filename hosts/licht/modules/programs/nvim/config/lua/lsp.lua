-- lua/lsp.lua: language servers, diagnostics, and the keys that go with them.
-- (Loaded by lua/plugins/lsp.lua once nvim-lspconfig and blink.cmp are ready.)
--
-- The servers themselves come from Nix (see default.nix), NOT from a plugin
-- like Mason: Mason downloads generic Linux binaries, which usually can't run
-- on NixOS. If a server is missing, add its package to default.nix.
--
-- Native Neovim API (0.11+), three calls:
--   vim.lsp.config("name", {...})  adjust a server's settings
--   vim.lsp.enable({"name", ...})  turn servers on; each starts when you open
--                                  a file of a matching filetype
--   vim.lsp.config("*", {...})     settings for ALL servers
-- nvim-lspconfig provides the base definition of each name; our
-- vim.lsp.config() calls are merged on top.

----------------------------------------------------------------------------
-- 1. What the editor tells every server it can do
----------------------------------------------------------------------------
local ok, blink = pcall(require, "blink.cmp")
if ok then
  vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() })
end

----------------------------------------------------------------------------
-- 2. Server settings (only where the defaults aren't what we want)
----------------------------------------------------------------------------
-- CSS: don't flag @tailwind / @apply / @theme as unknown rules.
-- (Your old config had a BufEnter autocmd for this: the settings below were
-- the real goal, and this is the proper place for them.)
vim.lsp.config("cssls", {
  settings = {
    css = { validate = true, lint = { unknownAtRules = "ignore" } },
    scss = { validate = true, lint = { unknownAtRules = "ignore" } },
    less = { validate = true, lint = { unknownAtRules = "ignore" } },
  },
})

-- Nix: fetch flake inputs automatically instead of asking every time.
vim.lsp.config("nil_ls", {
  settings = { ["nil"] = { nix = { flake = { autoArchive = true } } } },
})

-- Lua: tell lua_ls that `vim` exists and where Neovim's own Lua API lives,
-- so it stops reporting "undefined global vim" and can complete vim.api.*.
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

-- QML: the server binary is called qmlls6 on some distros and qmlls on
-- others. Use whichever exists on this machine.
vim.lsp.config("qmlls", {
  cmd = { vim.fn.executable("qmlls6") == 1 and "qmlls6" or "qmlls" },
})

vim.lsp.enable({
  "html",
  "cssls",
  "jsonls",
  "ts_ls",
  "eslint",
  "emmet_language_server",
  "tailwindcss",
  "pyright",
  "lua_ls",
  "nil_ls",
  "clangd",
  "qmlls",
})

----------------------------------------------------------------------------
-- 3. Diagnostics: the errors and warnings servers send
----------------------------------------------------------------------------
local function icon(codepoint)
  return vim.fn.nr2char(codepoint)
end
local severity = vim.diagnostic.severity

vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●" }, -- the message at the end of the line
  signs = {
    text = {
      [severity.ERROR] = icon(0xf057),
      [severity.WARN] = icon(0xf071),
      [severity.INFO] = icon(0xf05a),
      [severity.HINT] = icon(0xf0eb),
    },
  },
  underline = true,
  update_in_insert = false, -- don't nag while you're mid-word
  severity_sort = true, -- errors before warnings when they share a line
  float = { border = "rounded", source = true },
})

----------------------------------------------------------------------------
-- 4. Keys that only exist in buffers where a server is attached
----------------------------------------------------------------------------
-- Neovim 0.11+ already gives you, in any LSP buffer:
--   K        hover docs            grn  rename          gra  code action
--   grr      references            gri  implementation  grt  type definition
--   gO       symbols in this file  ]d / [d  next/previous diagnostic
--   <C-w>d   diagnostic float      (and <C-]> goes to the definition)
-- So we only add a few of our own. Run :help lsp-defaults to see them all.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp-keys", { clear = true }),
  desc = "LSP keymaps",
  callback = function(args)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("<leader>la", vim.lsp.buf.code_action, "Code action")
    map("<leader>lr", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ld", vim.diagnostic.open_float, "Show diagnostic")
  end,
})
