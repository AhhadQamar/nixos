-- lua/plugins/completion.lua: the autocomplete popup, snippets, and auto-pairs.

return {
  {
    -- blink.cmp: completion menu fed by the LSP, file paths, snippets and words
    -- in your buffers. Replaces NvChad's nvim-cmp + LuaSnip + 4 helper plugins.
    "saghen/blink.cmp",
    version = "1.*", -- follow release tags
    dependencies = { "rafamadriz/friendly-snippets" }, -- a big pack of ready-made snippets
    -- No `event`: it's a dependency of nvim-lspconfig, so it loads at startup
    -- (servers need its capabilities before they start).
    opts = {
      -- Keys while the menu is open. Tab/S-Tab walk the list and <CR> accepts,
      -- like NvChad. The rest of the "enter" preset: <C-Space> open,
      -- <C-e> close, <C-n>/<C-p> or arrows to select, <C-b>/<C-f> scroll docs.
      -- When no menu is open, Tab jumps between snippet fields, or types a Tab.
      keymap = {
        preset = "enter",
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        menu = { border = "rounded" },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 300,
          window = { border = "rounded" },
        },
      },
      signature = { enabled = true, window = { border = "rounded" } },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
      -- blink ships a fast Rust matcher as a downloaded binary, which a generic
      -- Linux binary can't run on NixOS without extra setup. The Lua matcher
      -- needs nothing downloaded and is plenty fast for normal files.
      fuzzy = { implementation = "lua" },
    },
  },

  {
    -- Type ( and get ), same for quotes and brackets.
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = { check_ts = true }, -- use treesitter to avoid pairing inside strings/comments
  },
}
