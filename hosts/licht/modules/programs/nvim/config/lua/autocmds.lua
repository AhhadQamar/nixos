local augroup = vim.api.nvim_create_augroup("user", { clear = true })

-- yaked text is highlighted
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

--filetype detection
vim.filetype.add({
  extension = { jinja = "htmldjango", jinja2 = "htmldjango", j2 = "htmldjango" },
  pattern = {
    [".*/templates/.*%.html"] = "htmldjango",
    [".*%.html%.j2"] = "htmldjango",
  },
})
