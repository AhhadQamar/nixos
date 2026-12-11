-- lua/options.lua: how the editor behaves.
--
-- Neovim already ships sensible defaults (incremental search, highlighted
-- matches, a true-colour terminal, etc.). `:help nvim-defaults` lists them.
-- So this file only sets what DIFFERS from those defaults.
--
-- vim.o   = set one option to one value        (vim.o.number = true)
-- vim.opt = same, but with list helpers        (vim.opt.x:append("y"))
-- Look any option up with :help 'optionname'  (e.g. :help 'timeoutlen')

local o = vim.o

-- Line numbers -----------------------------------------------------------
o.number = true -- show the line number of every line
o.numberwidth = 2 -- keep the number gutter narrow
o.cursorline = true -- highlight the line the cursor is on...
o.cursorlineopt = "number" -- ...but only its number, which is subtler
o.signcolumn = "yes" -- always reserve the icon column (git, diagnostics), so
-- the text doesn't jump sideways when one appears

-- Indentation ------------------------------------------------------------
-- tabstop     = how wide a literal Tab character is DISPLAYED
-- shiftwidth  = how many columns one indent level (>>, auto-indent) moves
-- expandtab   = press Tab, get spaces instead of a Tab character
-- Filetypes can override these: Python's built-in settings use 4, and
-- after/ftplugin/qml.lua does it for QML.
o.expandtab = true
o.tabstop = 2
o.shiftwidth = 2
o.softtabstop = 2
o.smartindent = true

-- Searching --------------------------------------------------------------
o.ignorecase = true -- /foo matches Foo and foo...
o.smartcase = true -- ...unless you type a capital: /Foo is case-sensitive
o.inccommand = "split" -- live preview of :s/old/new/ while you type it

-- Windows ----------------------------------------------------------------
o.splitbelow = true -- :split opens below the current window
o.splitright = true -- :vsplit opens to the right (reads more naturally)
o.splitkeep = "screen" -- opening/closing a split doesn't scroll the text around
o.laststatus = 3 -- ONE statusline for the whole screen, not one per window
o.winborder = "rounded" -- rounded borders on floating windows (hover, etc.)
-- (showmode stays on for now. It's the "-- INSERT --" text. We turn it off in
-- step 2, once a statusline shows the mode instead.)

-- Feel -------------------------------------------------------------------
o.mouse = "a" -- mouse works everywhere
o.scrolloff = 8 -- keep 8 lines visible above/below the cursor
o.confirm = true -- ":q" with unsaved changes asks instead of erroring
o.undofile = true -- undo history survives closing the file (~/.local/state/nvim/undo)
o.timeoutlen = 400 -- ms to wait for the next key of a multi-key shortcut
o.updatetime = 250 -- ms of idle before "CursorHold" fires (git signs, diagnostics)

-- Clipboard: yank/paste use the system clipboard (needs wl-clipboard, which
-- you have). Set after startup (vim.schedule) because finding the clipboard
-- tool is slow and would delay the first screen otherwise.
vim.schedule(function()
  o.clipboard = "unnamedplus"
end)

-- Odds and ends (these need the vim.opt list helpers) --------------------
vim.opt.fillchars = { eob = " " } -- hide the "~" on empty lines after the file ends
vim.opt.shortmess:append("sI") -- no intro splash screen
vim.opt.whichwrap:append("<>[]hl") -- h/l and arrows wrap to the previous/next line

-- Providers: bridges that let plugins written in Node/Python/Ruby/Perl talk
-- to Neovim. None of our plugins need them (copilot.vim starts node itself),
-- and disabling them skips a startup lookup and some :checkhealth warnings.
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
