-- lua/config/keymaps.lua
-- Requires vim.g.mapleader to be set before this file loads (see init.lua).

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

---------------------------------------------------------------------------
-- Registers: edit without clobbering the yank register
---------------------------------------------------------------------------
-- Plain x deletes into the black hole.
map("n", "x", '"_x', opts)

-- Delete/change into the black hole.
map({ "n", "v" }, "<leader>d", '"_d', opts)
map({ "n", "v" }, "<leader>D", '"_D', opts)
map({ "n", "v" }, "<leader>x", '"_c', opts) -- moved off <leader>c (CMake prefix)
map({ "n", "v" }, "<leader>X", '"_C', opts)

-- Paste the last yank (register 0), not the last delete.
map("n", "<leader>p", '"0p', opts)
map("n", "<leader>P", '"0P', opts)
map("v", "<leader>p", '"0p', opts)

---------------------------------------------------------------------------
-- Editing helpers
---------------------------------------------------------------------------
-- + increments; <C-a> is select-all below, so native increment is replaced.
-- "-" is left alone for oil.nvim; use native <C-x> to decrement.
map("n", "+", "<C-a>", opts)
map("n", "<C-a>", "ggVG", opts)

-- Delete word backwards into the black hole. This replaces native dw,
-- so remove it if you ever miss forward word deletes.
map("n", "dw", 'vb"_d', opts)

-- Open a line below/above without inheriting the comment leader.
map("n", "<leader>o", "o<Esc>^Da", opts)
map("n", "<leader>O", "O<Esc>^Da", opts)

---------------------------------------------------------------------------
-- Tabs and windows
---------------------------------------------------------------------------
map("n", "te", "<cmd>tabedit<CR>", opts)
map("n", "<Tab>", "<cmd>tabnext<CR>", opts)     -- note: overrides native <C-i>
map("n", "<S-Tab>", "<cmd>tabprevious<CR>", opts)

map("n", "ss", "<cmd>split<CR>", opts)
map("n", "sv", "<cmd>vsplit<CR>", opts)
map("n", "sh", "<C-w>h", opts)
map("n", "sj", "<C-w>j", opts)
map("n", "sk", "<C-w>k", opts)
map("n", "sl", "<C-w>l", opts)

---------------------------------------------------------------------------
-- Yanking locations and code blocks
---------------------------------------------------------------------------
local function yank_location(absolute)
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    vim.notify("Buffer has no file name", vim.log.levels.WARN)
    return
  end
  local path = absolute and vim.fn.fnamemodify(name, ":p") or vim.fn.fnamemodify(name, ":.")
  local text = path .. ":" .. vim.fn.line(".")
  vim.fn.setreg("+", text)
  vim.notify("Yanked " .. text)
end

map("n", "<leader>yf", function() yank_location(false) end, { desc = "Yank relative path:line" })
map("n", "<leader>yp", function() yank_location(true) end, { desc = "Yank absolute path:line" })

-- Yank the visual selection wrapped in a fenced code block tagged with the filetype.
map("v", "<leader>yc", function()
  local s = vim.fn.getpos("v")[2]
  local e = vim.fn.getpos(".")[2]
  if s > e then s, e = e, s end
  local body = vim.api.nvim_buf_get_lines(0, s - 1, e, false)
  local block = vim.list_extend({ "```" .. vim.bo.filetype }, body)
  table.insert(block, "```")
  vim.fn.setreg("+", table.concat(block, "\n"))
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end, { desc = "Yank selection as code block" })

---------------------------------------------------------------------------
-- Mappings carried over from _vimrc
---------------------------------------------------------------------------
map("n", "n", "nzz", { desc = "Next match, centered" })
map("n", "<F4>", "mqggVG=`qzz", { desc = "Re-indent file, keep marker q" })
map("i", "<F4>", "<Esc>mqggVG=`qzza", { desc = "Re-indent file, keep marker q" })
map("n", "<F12>", "<cmd>set list!<CR>", { desc = "Toggle list chars" })
map("i", "<F8>", "<Esc><cmd>nohlsearch<CR>a", { desc = "Clear search highlight" })
map("v", "<F5>", ":sort i<CR>", { desc = "Sort selection" })
map("i", "jj", "<Esc>", { desc = "Exit insert mode" })

-- Move line or selection up/down (VS Code's Alt+Up/Down)
map("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("i", "<A-j>", "<Esc><cmd>m .+1<CR>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<Esc><cmd>m .-2<CR>==gi", { desc = "Move line up" })
map("v", "<A-j>", ":<C-u>'<,'>m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":<C-u>'<,'>m '<-2<CR>gv=gv", { desc = "Move selection up" })

vim.keymap.set("n", "<leader>tt", function()
  vim.cmd("tabnew")
  vim.cmd("terminal")
  vim.cmd("startinsert")
end, { desc = "Open terminal in new tab" })

vim.keymap.set(
  "t",
  "<Esc><Esc>",
  [[<C-\><C-n>]],
  { desc = "Exit terminal mode" }
)

-- Insert-mode abbreviations for symbols that are annoying to type.
-- LHS must be "full-id", "end-id", or "non-id" or Vim rejects it with E474.
vim.cmd([[
  iabbrev chk ✓
  iabbrev xcr ✗
  iabbrev emd —
]])
