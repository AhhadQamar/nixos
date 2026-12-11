-- lua/autocmds.lua: "when X happens, do Y".
--
--   vim.api.nvim_create_autocmd(event, { group = ..., pattern = ..., callback = ... })
--
-- Events are things like FileType, BufWritePre, TextYankPost, ... (:help events).
-- Every autocmd goes in a named group created with `clear = true`. Without
-- that, re-sourcing the file would register each autocmd again and it would
-- run twice.

local augroup = vim.api.nvim_create_augroup("user", { clear = true })

-- Flash the text you just yanked, so you can see what yy / yap really copied.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Filetype detection -----------------------------------------------------
-- Neovim decides a file's "filetype" from its name. Everything else (syntax,
-- indent, formatter, LSP) hangs off that. Here we teach it our Flask
-- templates: any .html in a templates/ folder, plus .jinja/.j2 files, count
-- as "htmldjango". The point: prettier mangles {% %} and {{ }}, so these get
-- the djlint formatter instead (wired up in step 4).
-- (.qml needs no entry: Neovim already detects it.)
vim.filetype.add({
  extension = { jinja = "htmldjango", jinja2 = "htmldjango", j2 = "htmldjango" },
  pattern = {
    [".*/templates/.*%.html"] = "htmldjango",
    [".*%.html%.j2"] = "htmldjango",
  },
})
