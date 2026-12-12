-- lua/theme.lua: your colourscheme, built from the matugen palette.
--
-- How it works, end to end:
--   1. matugen writes ~/.cache/matugen/nvim-colors.lua: 14 colours that come
--      from your wallpaper (see desktop/matugen/templates/nvim-colors.lua).
--   2. This file reads them and says "keywords are magenta, strings are green,
--      the selection is `select`..." by defining HIGHLIGHT GROUPS.
--   3. A file watcher notices when matugen rewrites the palette and re-applies
--      everything, so Neovim recolours live when you change wallpaper.
--
-- A highlight group is just a name + colours/styles:
--   vim.api.nvim_set_hl(0, "Comment", { fg = "#7f849c", italic = true })
-- Neovim, treesitter, LSP and plugins all colour things by group name. The
-- tools for exploring them: put the cursor on anything and run :Inspect
-- (shows which groups colour it), and :hi GroupName shows a group's colours.

local M = {}

----------------------------------------------------------------------------
-- 1. Where the palette lives
----------------------------------------------------------------------------
local cache_home = vim.env.XDG_CACHE_HOME or (vim.env.HOME .. "/.cache")
local palette_dir = cache_home .. "/matugen"
local palette_file = "nvim-colors.lua"
local palette_path = palette_dir .. "/" .. palette_file

-- Used when the matugen file is missing or broken (a fresh install, or the
-- instant before matugen has run), so Neovim is never left unstyled.
local fallback = {
  bg = "#1e1e2e",
  surface = "#262637",
  border = "#45475a",
  select = "#3b3d57",
  dim = "#7f849c",
  fg = "#cdd6f4",
  accent = "#b4befe",
  on_accent = "#1e1e2e",
  red = "#f38ba8",
  yellow = "#f9e2af",
  green = "#a6e3a1",
  cyan = "#94e2d5",
  blue = "#89b4fa",
  magenta = "#cba6f7",
}

local colors = vim.deepcopy(fallback)
local transparent = true

-- dofile() runs the file and returns what it returns (a table of colours).
-- pcall() = "protected call": if the file is missing or half-written, we get
-- `false` back instead of an error. Every key is checked to be a "#rrggbb"
-- string, and any bad or missing one falls back to the default above.
local function load_palette()
  local ok, loaded = pcall(dofile, palette_path)
  if not (ok and type(loaded) == "table") then
    return false
  end
  local merged = {}
  for key, default in pairs(fallback) do
    local value = loaded[key]
    merged[key] = (type(value) == "string" and value:match("^#%x%x%x%x%x%x$")) and value
      or default
  end
  colors = merged
  return true
end

----------------------------------------------------------------------------
-- 2. Colour maths (so we can derive tints from the 14 colours we're given)
----------------------------------------------------------------------------
local function rgb(hex)
  hex = hex:gsub("^#", "")
  return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

-- Mix `top` over `base`. alpha 0 = all base, 1 = all top. Used for subtle
-- tints like "a faint red background behind an error".
local function blend(top, base, alpha)
  local tr, tg, tb = rgb(top)
  local br, bgr, bb = rgb(base)
  local function mix(t, b)
    return math.floor(t * alpha + b * (1 - alpha) + 0.5)
  end
  return string.format("#%02x%02x%02x", mix(tr, br), mix(tg, bgr), mix(tb, bb))
end

local function is_light(hex)
  local r, g, b = rgb(hex)
  return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255 > 0.5
end

----------------------------------------------------------------------------
-- 3. The highlight groups, in four families. Each returns { Group = spec }.
----------------------------------------------------------------------------

-- 3a. The editor itself: background, numbers, selection, search, popups...
local function editor(c, bg)
  return {
    Normal = { fg = c.fg, bg = bg }, -- bg = "NONE" when transparent
    NormalNC = { link = "Normal" }, -- inactive windows
    NormalFloat = { fg = c.fg, bg = c.surface }, -- floating windows
    FloatBorder = { fg = c.dim, bg = c.surface },
    FloatTitle = { fg = c.accent, bg = c.surface, bold = true },

    LineNr = { fg = c.dim },
    CursorLine = { bg = c.surface },
    CursorLineNr = { fg = c.accent, bold = true },
    FoldColumn = { fg = c.dim },
    Folded = { fg = c.dim, bg = c.surface },
    ColorColumn = { bg = c.surface },
    NonText = { fg = c.border },
    Whitespace = { fg = c.border },
    SpecialKey = { fg = c.border },
    Conceal = { fg = c.dim },
    WinSeparator = { fg = c.border },

    Visual = { bg = c.select },
    VisualNOS = { link = "Visual" },
    Search = { fg = c.fg, bg = blend(c.yellow, c.bg, 0.3) }, -- all matches
    CurSearch = { fg = c.on_accent, bg = c.accent, bold = true }, -- the current one
    IncSearch = { link = "CurSearch" },
    Substitute = { fg = c.on_accent, bg = c.red },
    MatchParen = { fg = c.accent, bg = blend(c.accent, c.bg, 0.25), bold = true },
    QuickFixLine = { bg = c.select },

    Pmenu = { fg = c.fg, bg = c.surface }, -- completion menu
    PmenuSel = { fg = c.fg, bg = c.select, bold = true },
    PmenuSbar = { bg = c.surface },
    PmenuThumb = { bg = c.border },
    PmenuExtra = { fg = c.dim },
    PmenuMatch = { fg = c.accent, bold = true }, -- the typed part of a match
    PmenuMatchSel = { fg = c.accent, bg = c.select, bold = true },
    WildMenu = { link = "PmenuSel" },

    StatusLine = { fg = c.fg, bg = c.surface },
    StatusLineNC = { fg = c.dim, bg = c.surface },
    WinBar = { fg = c.fg },
    WinBarNC = { fg = c.dim },
    TabLine = { fg = c.dim, bg = c.surface },
    TabLineSel = { fg = c.fg, bg = c.select, bold = true },
    TabLineFill = { bg = c.surface },

    Directory = { fg = c.blue },
    Title = { fg = c.accent, bold = true },
    ErrorMsg = { fg = c.red },
    WarningMsg = { fg = c.yellow },
    ModeMsg = { fg = c.accent, bold = true }, -- the "-- INSERT --" text
    MoreMsg = { fg = c.green },
    Question = { fg = c.blue },

    DiffAdd = { bg = blend(c.green, c.bg, 0.18) },
    DiffChange = { bg = blend(c.blue, c.bg, 0.15) },
    DiffDelete = { fg = c.red, bg = blend(c.red, c.bg, 0.18) },
    DiffText = { bg = blend(c.blue, c.bg, 0.32) },
    Added = { fg = c.green },
    Changed = { fg = c.blue },
    Removed = { fg = c.red },

    SpellBad = { undercurl = true, sp = c.red },
    SpellCap = { undercurl = true, sp = c.yellow },
    SpellRare = { undercurl = true, sp = c.magenta },
    SpellLocal = { undercurl = true, sp = c.cyan },
  }
end

-- 3b. Classic syntax groups. These are the old Vim names; most treesitter
-- captures fall back to them, so defining them colours nearly everything.
local function syntax(c)
  local muted = blend(c.fg, c.bg, 0.6)
  return {
    Comment = { fg = c.dim, italic = true },
    Constant = { fg = c.yellow },
    String = { fg = c.green },
    Character = { fg = c.green },
    Number = { fg = c.yellow },
    Boolean = { fg = c.yellow },
    Float = { fg = c.yellow },
    Identifier = { fg = c.fg },
    Function = { fg = c.blue },
    Statement = { fg = c.magenta }, -- if, for, return...
    Conditional = { link = "Statement" },
    Repeat = { link = "Statement" },
    Label = { link = "Statement" },
    Exception = { link = "Statement" },
    Keyword = { link = "Statement" },
    Operator = { fg = muted },
    PreProc = { fg = c.magenta }, -- #include, imports
    Include = { link = "PreProc" },
    Define = { link = "PreProc" },
    Macro = { link = "PreProc" },
    PreCondit = { link = "PreProc" },
    Type = { fg = c.cyan },
    StorageClass = { link = "Type" },
    Structure = { link = "Type" },
    Typedef = { link = "Type" },
    Special = { fg = c.accent }, -- builtins, the wallpaper's accent colour
    SpecialChar = { fg = c.cyan },
    Tag = { fg = c.red },
    Delimiter = { fg = muted }, -- brackets, commas
    SpecialComment = { fg = c.dim, bold = true },
    Debug = { fg = c.red },
    Underlined = { underline = true },
    Ignore = { fg = c.dim },
    Error = { fg = c.red, bold = true },
    Todo = { fg = c.bg, bg = c.yellow, bold = true },
  }
end

-- 3c. Treesitter "captures" (@name). Neovim links most of these to the
-- classic groups above, so we only list where we want something different.
local function treesitter(c)
  local muted = blend(c.fg, c.bg, 0.6)
  return {
    ["@variable"] = { fg = c.fg },
    ["@variable.builtin"] = { fg = c.red }, -- self, this
    ["@variable.parameter"] = { fg = c.fg, italic = true },
    ["@variable.member"] = { fg = c.fg },
    ["@property"] = { fg = c.fg },
    ["@property.css"] = { fg = c.cyan },
    ["@property.scss"] = { fg = c.cyan },
    ["@property.json"] = { fg = c.blue },
    ["@property.yaml"] = { fg = c.blue },
    ["@constant.builtin"] = { link = "Constant" }, -- nil, None, null
    ["@constructor"] = { link = "Type" },
    ["@keyword.function"] = { fg = c.magenta },
    ["@string.escape"] = { fg = c.cyan },
    ["@string.regexp"] = { fg = c.cyan },
    ["@tag"] = { fg = c.red }, -- <div>
    ["@tag.builtin"] = { link = "@tag" },
    ["@tag.attribute"] = { fg = c.yellow },
    ["@tag.delimiter"] = { fg = muted },

    ["@markup.heading"] = { fg = c.accent, bold = true },
    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.link"] = { fg = c.blue },
    ["@markup.link.url"] = { fg = c.cyan, underline = true },
    ["@markup.raw"] = { fg = c.green },
    ["@markup.list"] = { fg = c.accent },
    ["@markup.quote"] = { fg = c.dim, italic = true },

    ["@comment.todo"] = { fg = c.bg, bg = c.blue, bold = true },
    ["@comment.note"] = { fg = c.bg, bg = c.cyan, bold = true },
    ["@comment.warning"] = { fg = c.bg, bg = c.yellow, bold = true },
    ["@comment.error"] = { fg = c.bg, bg = c.red, bold = true },

    ["@diff.plus"] = { fg = c.green },
    ["@diff.minus"] = { fg = c.red },
    ["@diff.delta"] = { fg = c.blue },
  }
end

-- 3d. Diagnostics (errors/warnings from LSP) and LSP's own highlights.
local function diagnostics(c)
  local groups = {
    DiagnosticDeprecated = { strikethrough = true, sp = c.dim },
    DiagnosticUnnecessary = { fg = c.dim },
    LspReferenceText = { bg = blend(c.fg, c.bg, 0.1) }, -- other uses of the symbol
    LspReferenceRead = { bg = blend(c.fg, c.bg, 0.1) },
    LspReferenceWrite = { bg = blend(c.fg, c.bg, 0.16) },
    LspInlayHint = { fg = c.dim, bg = blend(c.fg, c.bg, 0.06), italic = true },
    LspSignatureActiveParameter = { fg = c.accent, underline = true },
    LspCodeLens = { fg = c.dim },
  }
  -- One loop makes five groups x four flavours instead of 20 hand-typed lines.
  local severities = {
    Error = c.red,
    Warn = c.yellow,
    Info = c.blue,
    Hint = c.cyan,
    Ok = c.green,
  }
  for name, color in pairs(severities) do
    groups["Diagnostic" .. name] = { fg = color }
    groups["DiagnosticUnderline" .. name] = { undercurl = true, sp = color }
    groups["DiagnosticVirtualText" .. name] = { fg = color, bg = blend(color, c.bg, 0.12) }
    groups["DiagnosticVirtualLines" .. name] = { fg = color }
  end
  return groups
end

----------------------------------------------------------------------------
-- 4. Applying it
----------------------------------------------------------------------------
function M.apply()
  local c = colors

  -- Setting 'background' while a colourscheme name is set makes Neovim try to
  -- RELOAD that colourscheme by name, and ours isn't a file in colors/, so it
  -- would error. Clear the name first, set it again at the end.
  vim.g.colors_name = nil
  local want = is_light(c.bg) and "light" or "dark"
  if vim.o.background ~= want then
    vim.o.background = want
  end

  vim.cmd("highlight clear") -- forget every group (including old theme's)
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end
  vim.o.termguicolors = true -- (already the default; here for clarity)
  vim.g.colors_name = "matugen"

  -- "NONE" as a background means "don't paint one": the terminal's own
  -- (transparent) background shows through. Only Normal needs this; every
  -- other group without a bg inherits it.
  local bg = transparent and "NONE" or c.bg

  for _, family in ipairs({ editor(c, bg), syntax(c), treesitter(c), diagnostics(c) }) do
    for group, spec in pairs(family) do
      vim.api.nvim_set_hl(0, group, spec)
    end
  end

  -- Colours for :terminal buffers inside Neovim (ANSI 0-15).
  local ansi = {
    c.surface, c.red, c.green, c.yellow, c.blue, c.magenta, c.cyan, c.fg,
    c.dim, c.red, c.green, c.yellow, c.blue, c.magenta, c.cyan, c.fg,
  }
  for i, color in ipairs(ansi) do
    vim.g["terminal_color_" .. (i - 1)] = color
  end
end

-- Apply, then tell everything else that colours changed. The "ColorScheme"
-- event is what plugins (and our future statusline) listen for to re-derive
-- THEIR colours from ours.
local function refresh()
  M.apply()
  vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })
end

function M.reload()
  if load_palette() then
    refresh()
  end
end

function M.toggle_transparent()
  transparent = not transparent
  refresh()
  vim.notify("Transparent background: " .. (transparent and "on" or "off"))
end

function M.palette()
  return colors
end

----------------------------------------------------------------------------
-- 5. Live reload: watch the palette directory
----------------------------------------------------------------------------
-- vim.uv is libuv, Neovim's event loop. We watch the DIRECTORY, not the file,
-- because many programs "save" by writing a new file and renaming it over the
-- old one, which would silently kill a watch placed on the file itself.
local watcher, timer

local function watch()
  if watcher or not vim.uv.fs_stat(palette_dir) then
    return
  end
  watcher = vim.uv.new_fs_event()
  timer = vim.uv.new_timer()
  watcher:start(palette_dir, {}, function(err, filename)
    if err or filename ~= palette_file then
      return -- some other matugen output changed; not ours
    end
    -- Writes often arrive as a burst of events: wait 100 ms of quiet, once.
    timer:stop()
    -- This callback runs in libuv's "fast context" where most vim.api calls are
    -- forbidden. schedule_wrap hands the work to the normal main loop.
    timer:start(100, 0, vim.schedule_wrap(M.reload))
  end)
end

----------------------------------------------------------------------------
-- 6. Entry point (called from init.lua)
----------------------------------------------------------------------------
function M.setup(opts)
  opts = opts or {}
  if opts.transparent ~= nil then
    transparent = opts.transparent
  end
  load_palette() -- if this fails we simply keep the fallback colours
  M.apply()
  watch()
end

return M
