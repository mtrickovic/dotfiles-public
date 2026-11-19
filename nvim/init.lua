vim.g.mapleader = " "

require("config.options")
require("config.autocmds")
require("config.keymaps")

-- Colorscheme
if vim.fn.exists("&termguicolors") == 1
  and vim.fn.exists("&winblend") == 1 then
  vim.opt.termguicolors = true
  vim.opt.winblend = 0
  vim.opt.wildoptions = "pum"
  vim.opt.pumblend = 5
end

-- Fix telescope treesitter preview compatibility
if not vim.treesitter.ft_to_lang then
  vim.treesitter.ft_to_lang = function(ft)
    local ok, lang = pcall(vim.treesitter.language.get_lang, ft)
    if ok and lang then
      return lang
    end
    return ft
  end
end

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

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"

vim.opt.foldenable = false
vim.opt.foldlevel = 99

-- Insert-mode abbreviations for symbols that are annoying to type
-- NOTE: LHS must be "full-id" (all keyword chars), "end-id" (last char
-- keyword, rest non-keyword), or "non-id" (last char non-keyword) -- mixing
-- punctuation + multiple letters like ",check" is none of these and Vim
-- rejects it with E474.
vim.cmd([[
  iabbrev chk ✓
  iabbrev xcr ✗
  iabbrev emd —
]])

-- Transparent background for Neovim highlight groups.
-- Note: Requires terminal emulator transparency (Ghostty, Alacritty, Kitty, etc.).
local function set_transparent()
  local groups = {
    "Normal",
    "NormalNC",
    "NormalFloat",
    "FloatBorder",
    "SignColumn",
    "EndOfBuffer",
    "MsgArea",
    "Pmenu",
    "PmenuSbar",
    "WinBar",
    "WinBarNC",
    "StatusLine",
    "StatusLineNC",
    "TelescopeNormal",
    "TelescopeBorder",
    "NvimTreeNormal",
    "NvimTreeNormalNC",
    "NvimTreeEndOfBuffer",
  }

  for _, group in ipairs(groups) do
    vim.api.nvim_set_hl(0, group, {
      bg = "none",
      ctermbg = "none",
      force = true,
    })
  end
end

-- Dedicated augroup ensures autocmds aren't duplicated on reload
local transparent_grp =
  vim.api.nvim_create_augroup("UserTransparentBg", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
  group = transparent_grp,
  pattern = "*",
  callback = set_transparent,
  desc = "Apply background transparency across highlight groups",
})

-- Apply once for the default colorscheme loaded at startup
set_transparent()
require("config.plugins")
