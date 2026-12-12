-- lua/statusline.lua: the bar at the bottom, written by hand.
--
-- Neovim's 'statusline' option is a format string with special codes:
--   %#Group#   switch to highlight group "Group" (colours from theme.lua)
--   %=         push everything after it to the right edge
--   %l %c %p   line number, column, percentage through the file
--   %%         a literal percent sign
-- (:help 'statusline' lists them all.)
--
-- Instead of one long string, we use  %!v:lua.require'statusline'.render()
-- which tells Neovim: "call this Lua function and use the string it returns".
-- The function runs on every redraw (every cursor move), so it must stay cheap:
-- no file reads, no shelling out.

local M = {}

-- Icons are Nerd Font characters. We build them from their code points so the
-- file stays plain ASCII; if a glyph shows as a box, your font lacks it.
local function icon(codepoint)
  return vim.fn.nr2char(codepoint)
end

local icons = {
  branch = icon(0xe0a0),
  error = icon(0xf057),
  warn = icon(0xf071),
  info = icon(0xf05a),
  hint = icon(0xf0eb),
  lsp = icon(0xf085),
  lock = icon(0xf023),
  dot = icon(0x25cf),
}

----------------------------------------------------------------------------
-- Modes: what to call each one, and which colour block to draw it in.
-- nvim_get_mode().mode returns codes like "n", "i", "v", "V", "\22" (Ctrl-V),
-- and longer ones such as "no" (waiting for a motion). The lookup tries the
-- exact code, then just its first letter, then falls back to Normal.
----------------------------------------------------------------------------
local modes = {
  n = { "NORMAL", "StlNormal" },
  i = { "INSERT", "StlInsert" },
  v = { "VISUAL", "StlVisual" },
  V = { "V-LINE", "StlVisual" },
  ["\22"] = { "V-BLOCK", "StlVisual" },
  s = { "SELECT", "StlVisual" },
  S = { "S-LINE", "StlVisual" },
  ["\19"] = { "S-BLOCK", "StlVisual" },
  R = { "REPLACE", "StlReplace" },
  c = { "COMMAND", "StlCommand" },
  t = { "TERMINAL", "StlTerminal" },
  ["!"] = { "SHELL", "StlTerminal" },
}

----------------------------------------------------------------------------
-- Colours: our own Stl* groups, derived from the theme's palette.
-- theme.lua runs `highlight clear` when it re-applies, which wipes these, so
-- we redefine them whenever the "ColorScheme" event fires.
----------------------------------------------------------------------------
local function define_highlights()
  local c = require("theme").palette()
  local function hl(name, spec)
    vim.api.nvim_set_hl(0, name, spec)
  end

  local bar = c.surface -- same as the StatusLine group in theme.lua
  hl("StlText", { fg = c.fg, bg = bar })
  hl("StlMuted", { fg = c.dim, bg = bar })
  hl("StlBranch", { fg = c.magenta, bg = bar })
  hl("StlAdded", { fg = c.green, bg = bar })
  hl("StlChanged", { fg = c.blue, bg = bar })
  hl("StlRemoved", { fg = c.red, bg = bar })
  hl("StlModified", { fg = c.yellow, bg = bar })
  hl("StlRecording", { fg = c.red, bg = bar, bold = true })
  hl("StlError", { fg = c.red, bg = bar })
  hl("StlWarn", { fg = c.yellow, bg = bar })
  hl("StlInfo", { fg = c.blue, bg = bar })
  hl("StlHint", { fg = c.cyan, bg = bar })

  -- The coloured mode blocks: dark text on a solid colour.
  local function block(name, color, text)
    hl(name, { fg = text or c.bg, bg = color, bold = true })
  end
  block("StlNormal", c.accent, c.on_accent)
  block("StlInsert", c.green)
  block("StlVisual", c.magenta)
  block("StlReplace", c.red)
  block("StlCommand", c.yellow)
  block("StlTerminal", c.cyan)
end

----------------------------------------------------------------------------
-- Pieces
----------------------------------------------------------------------------
local function filename(buf, bo)
  local name
  if bo.buftype == "terminal" then
    name = "terminal"
  elseif bo.buftype ~= "" and bo.buftype ~= "help" then
    name = "[" .. bo.buftype .. "]" -- quickfix, prompt, scratch buffers...
  else
    name = vim.api.nvim_buf_get_name(buf)
    -- ":~:." = path relative to the current directory (or ~ if outside it)
    name = name ~= "" and vim.fn.fnamemodify(name, ":~:.") or "[No Name]"
  end
  name = (name:gsub("%%", "%%%%")) -- a "%" in a filename must be escaped
  if bo.modified then
    name = name .. " %#StlModified#" .. icons.dot
  end
  if bo.readonly or not bo.modifiable then
    name = name .. " %#StlMuted#" .. icons.lock
  end
  return name
end

local function diagnostics(buf)
  local counts = vim.diagnostic.count(buf) -- { [severity] = number }
  local s = vim.diagnostic.severity
  local out = {}
  for _, item in ipairs({
    { s.ERROR, "StlError", icons.error },
    { s.WARN, "StlWarn", icons.warn },
    { s.INFO, "StlInfo", icons.info },
    { s.HINT, "StlHint", icons.hint },
  }) do
    local n = counts[item[1]]
    if n and n > 0 then
      out[#out + 1] = "%#" .. item[2] .. "#" .. item[3] .. " " .. n
    end
  end
  return table.concat(out, "%#StlText# ")
end

local function lsp_names(buf)
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    names[#names + 1] = client.name
  end
  return table.concat(names, ", ")
end

----------------------------------------------------------------------------
-- The statusline itself
----------------------------------------------------------------------------
function M.render()
  -- statusline_winid = the window being drawn (not necessarily the focused one)
  local buf = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
  local bo = vim.bo[buf]
  local mode = vim.api.nvim_get_mode().mode
  local m = modes[mode] or modes[mode:sub(1, 1)] or modes.n

  -- Left side
  local left = { "%#" .. m[2] .. "# " .. m[1] .. " " }

  -- With 'showmode' off, Neovim stops telling you a macro is recording, so we do.
  local recording = vim.fn.reg_recording()
  if recording ~= "" then
    left[#left + 1] = "%#StlRecording#recording @" .. recording
  end

  -- vim.b.gitsigns_* are filled in by the gitsigns plugin (step 6). Until it
  -- is installed they're nil and these parts simply don't appear.
  local branch = vim.b[buf].gitsigns_head
  if branch and branch ~= "" then
    left[#left + 1] = "%#StlBranch#" .. icons.branch .. " " .. branch
  end

  left[#left + 1] = "%#StlText#" .. filename(buf, bo)

  local git = vim.b[buf].gitsigns_status_dict
  if git then
    local parts = {}
    if (git.added or 0) > 0 then
      parts[#parts + 1] = "%#StlAdded#+" .. git.added
    end
    if (git.changed or 0) > 0 then
      parts[#parts + 1] = "%#StlChanged#~" .. git.changed
    end
    if (git.removed or 0) > 0 then
      parts[#parts + 1] = "%#StlRemoved#-" .. git.removed
    end
    if #parts > 0 then
      left[#left + 1] = table.concat(parts, "%#StlText# ")
    end
  end

  -- Right side
  local right = {}
  local diag = diagnostics(buf)
  if diag ~= "" then
    right[#right + 1] = diag
  end
  local lsp = lsp_names(buf)
  if lsp ~= "" then
    right[#right + 1] = "%#StlMuted#" .. icons.lsp .. " " .. lsp
  end
  if bo.filetype ~= "" then
    right[#right + 1] = "%#StlMuted#" .. bo.filetype
  end
  -- Position, in the same coloured block as the mode, to bookend the bar.
  right[#right + 1] = "%#" .. m[2] .. "# %l:%c  %p%% "

  local gap = "%#StlText#  "
  return table.concat(left, gap) .. "%#StlText#%=" .. table.concat(right, gap)
end

----------------------------------------------------------------------------
function M.setup()
  define_highlights()
  local group = vim.api.nvim_create_augroup("statusline", { clear = true })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    desc = "Re-derive statusline colours after the theme changes",
    callback = define_highlights,
  })

  -- Neovim redraws the statusline on cursor moves and mode changes, but not
  -- always when these happen. And some events fire BEFORE their state updates
  -- (RecordingLeave: reg_recording() still reports the old value), so we
  -- schedule the redraw to run just after.
  vim.api.nvim_create_autocmd(
    { "RecordingEnter", "RecordingLeave", "DiagnosticChanged", "LspAttach", "LspDetach" },
    {
      group = group,
      desc = "Redraw the statusline",
      callback = function()
        vim.schedule(function()
          vim.cmd.redrawstatus()
        end)
      end,
    }
  )

  vim.o.statusline = "%!v:lua.require'statusline'.render()"
end

return M
