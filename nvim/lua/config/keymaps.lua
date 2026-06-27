local map = vim.keymap.set

-- Clear search highlights
map("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search highlights" })

-- Save
map("n", "<leader>w", ":w<CR>", { desc = "Save file" })

-- Quit
map("n", "<leader>qq", ":qa<CR>", { desc = "Quit all" })

-- Window navigation — falls through to tmux pane when at nvim's edge
local function navigate(dir)
  local dirs = { h = "L", j = "D", k = "U", l = "R" }
  local win = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. dir)
  if vim.api.nvim_get_current_win() == win then
    vim.fn.system("tmux select-pane -" .. dirs[dir])
  end
end
map("n", "<C-h>", function() navigate("h") end, { desc = "Move to left window/pane" })
map("n", "<C-j>", function() navigate("j") end, { desc = "Move to bottom window/pane" })
map("n", "<C-k>", function() navigate("k") end, { desc = "Move to top window/pane" })
map("n", "<C-l>", function() navigate("l") end, { desc = "Move to right window/pane" })

-- Window resizing
map("n", "<C-Up>",    ":resize +2<CR>",          { desc = "Increase window height" })
map("n", "<C-Down>",  ":resize -2<CR>",           { desc = "Decrease window height" })
map("n", "<C-Left>",  ":vertical resize -2<CR>",  { desc = "Decrease window width" })
map("n", "<C-Right>", ":vertical resize +2<CR>",  { desc = "Increase window width" })

-- Buffer navigation
map("n", "<S-h>", ":bprevious<CR>", { desc = "Previous buffer" })
map("n", "<S-l>", ":bnext<CR>",     { desc = "Next buffer" })
map("n", "<leader>bd", ":bdelete<CR>", { desc = "Delete buffer" })

-- Move lines in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Keep cursor centered when scrolling
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n",     "nzzzv")
map("n", "N",     "Nzzzv")

-- Paste without overwriting register
map("v", "p", '"_dP', { desc = "Paste without yanking" })

-- Better indenting in visual mode (stay in mode)
map("v", "<", "<gv")
map("v", ">", ">gv")

-- New splits
map("n", "<leader>|", ":vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>-", ":split<CR>",  { desc = "Horizontal split" })
