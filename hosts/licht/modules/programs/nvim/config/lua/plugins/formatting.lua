-- lua/plugins/formatting.lua: format code with external tools (conform.nvim).
--
-- Servers can format too, but dedicated formatters (prettier, black, stylua...)
-- are better and consistent between editors. conform picks a formatter by
-- filetype; with lsp_format = "fallback" it uses the language server only when
-- no formatter is listed for that filetype.
-- Check what's set up for a file with :ConformInfo.
-- The formatter programs come from Nix (default.nix).

return {
  "stevearc/conform.nvim",
  event = "BufWritePre", -- load right before the first save
  cmd = "ConformInfo",
  -- `keys` = load the plugin the first time you press these, and map them.
  keys = {
    {
      "<leader>lf",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "x" },
      desc = "Format buffer",
    },
    {
      "<leader>uf",
      function()
        -- vim.g.autoformat is nil until first toggled, which counts as "on".
        vim.g.autoformat = vim.g.autoformat == false
        vim.notify("Format on save: " .. (vim.g.autoformat and "on" or "off"))
      end,
      desc = "Toggle format on save",
    },
  },
  opts = {
    formatters_by_ft = {
      -- Web
      html = { "prettier" },
      css = { "prettier" },
      scss = { "prettier" },
      less = { "prettier" },
      javascript = { "prettier" },
      javascriptreact = { "prettier" },
      typescript = { "prettier" },
      typescriptreact = { "prettier" },
      json = { "prettier" },
      markdown = { "prettier" },
      -- Flask/Jinja templates: prettier would mangle {% %} and {{ }}
      htmldjango = { "djlint" },
      -- Systems and scripting
      c = { "clang_format" },
      cpp = { "clang_format" },
      python = { "black", "isort" },
      qml = { "qmlformat" },
      nix = { "alejandra" },
      lua = { "stylua" },
    },

    -- Per-formatter extra arguments.
    formatters = {
      black = { prepend_args = { "--fast", "--line-length", "88" } },
      isort = { prepend_args = { "--profile", "black" } },
      djlint = { prepend_args = { "--profile", "jinja", "--indent", "2" } },
      clang_format = {
        prepend_args = { "-style={ IndentWidth: 4, TabWidth: 4, UseTab: Never }" },
      },
    },

    -- Runs before every save. Returning nil skips formatting (when toggled off).
    format_on_save = function(bufnr)
      if vim.g.autoformat == false or vim.b[bufnr].autoformat == false then
        return
      end
      -- djlint and black are Python programs with a slow cold start: give them longer.
      local slow = { htmldjango = true, python = true }
      return {
        timeout_ms = slow[vim.bo[bufnr].filetype] and 10000 or 2000,
        lsp_format = "fallback",
      }
    end,
  },
}
