-- Transparent backgrounds for highlight groups.
-- Requires a terminal with background transparency.
local M = {}

local groups = {
  "Normal", "NormalNC", "NormalFloat", "FloatBorder",
  "SignColumn", "EndOfBuffer", "MsgArea",
  "Pmenu", "PmenuSbar",
  "WinBar", "WinBarNC",
  "StatusLine", "StatusLineNC",
  "TelescopeNormal", "TelescopeBorder",
  "NvimTreeNormal", "NvimTreeNormalNC", "NvimTreeEndOfBuffer",
}

local function set_transparent()
  for _, group in ipairs(groups) do
    vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none", force = true })
  end
end

local augroup = vim.api.nvim_create_augroup("UserTransparentBg", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
  group = augroup,
  pattern = "*",
  callback = set_transparent,
  desc = "Apply background transparency across highlight groups",
})

set_transparent()

return M
