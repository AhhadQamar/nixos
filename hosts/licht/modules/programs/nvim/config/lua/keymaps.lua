local map = vim.keymap.set

-- Basics -----------------------------------------------------------------
map("i", "jk", "<Esc>", { desc = "Leave insert mode" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map({ "n", "i", "x" }, "<C-s>", "<cmd>w<CR>", { desc = "Save file" })

-- Moving around ----------------------------------------------------------
-- After a half-page jump or a search jump, re-centre the cursor line (zz).
-- "zv" opens a fold if the match is inside one.
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down, centred" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up, centred" })
map("n", "n", "nzzzv", { desc = "Next search match, centred" })
map("n", "N", "Nzzzv", { desc = "Previous search match, centred" })

-- Windows (splits) -------------------------------------------------------
-- Plain Neovim version. In step 6 the vim-tmux-navigator plugin takes over
-- these same keys so they also cross into tmux panes.
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split vertically" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split horizontally" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close this split" })

map("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Taller" })
map("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Shorter" })
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Narrower" })
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Wider" })

-- Editing ----------------------------------------------------------------
-- Move the selected lines up/down; "gv=gv" re-selects and re-indents them.
map("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Keep the selection after indenting, so you can press > again.
map("x", "<", "<gv", { desc = "Indent left, keep selection" })
map("x", ">", ">gv", { desc = "Indent right, keep selection" })

-- Normally pasting over a selection REPLACES your clipboard with the text you
-- just overwrote. In Visual mode, P pastes without doing that.
map("x", "p", "P", { desc = "Paste without overwriting the register" })

-- Delete into the "black hole" register: removes text without touching the
-- clipboard. <leader>d is an operator, so <leader>dd deletes a line, <leader>dw
-- a word, and so on.
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without yanking" })

-- ":t." copies the current line below it, without touching any register.
map("n", "<leader>yd", "<cmd>t.<CR>", { desc = "Duplicate line" })
map("n", "<leader>a", "ggVG", { desc = "Select all" })

-- Replace every whole-word match of the word under the cursor. The cursor is
-- left in the replacement part, ready to type. (<C-r><C-w> = word under cursor)
map(
  "n",
  "<leader>rw",
  [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
  { desc = "Replace word under cursor" }
)

-- Toggle line numbers.
map("n", "<leader>n", "<cmd>set number!<CR>", { desc = "Toggle line numbers" })
map("n", "<leader>rn", "<cmd>set relativenumber!<CR>", { desc = "Toggle relative numbers" })

-- UI toggles. The theme lives in lua/theme.lua.
map("n", "<leader>ut", function()
  require("theme").toggle_transparent()
end, { desc = "Toggle transparent background" })

-- "gcc" / "gc" are Neovim's built-in comment operators. Our key just calls
-- them, which is why it needs remap = true.
map("n", "<leader>/", "gcc", { desc = "Toggle comment", remap = true })
map("x", "<leader>/", "gc", { desc = "Toggle comment", remap = true })

-- Terminal ---------------------------------------------------------------
map("n", "<leader>tt", "<cmd>split | terminal<CR>", { desc = "Terminal in a split" })
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Leave terminal mode" })
