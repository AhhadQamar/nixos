-- lua/plugins/treesitter.lua: real syntax highlighting.
--
-- Plain Vim highlights code with regular expressions, which gets confused by
-- anything nested or multi-line. Treesitter instead PARSES the file into a
-- syntax tree (like a compiler does) and colours by what each piece actually
-- is: a function name, a string, a type...
--
-- Two ingredients per language:
--   * a PARSER (compiled C code that builds the tree). nvim-treesitter downloads
--     and compiles these for you, using gcc and the tree-sitter CLI from Nix.
--   * QUERIES (small files that say "a node of kind X is called @function").
--     Those @names are the "captures" that theme.lua colours.
-- Explore with :InspectTree (the tree of the current file) and :Inspect
-- (what colours the thing under the cursor).

-- Languages we want parsers for. To add one later, add it here and restart.
local wanted = {
  -- web
  "html", "css", "javascript", "jsdoc", "typescript", "tsx", "json",
  -- systems and scripting
  "c", "cpp", "cmake", "make", "python", "bash", "qmljs",
  -- config and prose
  "nix", "lua", "vim", "vimdoc", "query", "yaml", "toml", "dockerfile",
  "markdown", "markdown_inline", "regex",
  -- git
  "diff", "gitcommit",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main", -- the rewrite; the old "master" branch is frozen
  lazy = false, -- this plugin does not support being lazy-loaded
  build = ":TSUpdate", -- lazy runs this after installing/updating the plugin
  config = function()
    local ts = require("nvim-treesitter")
    ts.setup({})

    -- Files of some filetypes use a parser with a different name.
    vim.treesitter.language.register("qmljs", "qml")
    -- Flask templates: use the HTML parser. The {{ }} / {% %} bits won't get
    -- special colours, but tags and attributes will.
    vim.treesitter.language.register("html", "htmldjango")

    -- Install whatever's missing. This is asynchronous: on the very first launch
    -- it works in the background for a minute or two (watch the messages).
    local installed = require("nvim-treesitter.config").get_installed()
    local missing = vim.tbl_filter(function(lang)
      return not vim.tbl_contains(installed, lang)
    end, wanted)
    if #missing > 0 then
      ts.install(missing)
    end

    -- Installing parsers does NOT turn highlighting on. Neovim has to be told,
    -- per buffer, when the filetype is set. pcall: if no parser exists for this
    -- filetype (or it isn't installed yet) this quietly does nothing and Vim's
    -- regex syntax highlighting stays in charge.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
      desc = "Start treesitter highlighting",
      callback = function(args)
        pcall(vim.treesitter.start, args.buf)
      end,
    })
  end,
}
