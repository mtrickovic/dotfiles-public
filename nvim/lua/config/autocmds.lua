-- lua/config/autocmds.lua
local group = vim.api.nvim_create_augroup("UserFiletypeOptions", { clear = true })

local function on_filetype(fts, settings)
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = fts,
    callback = function()
      for name, value in pairs(settings) do
        vim.opt_local[name] = value
      end
    end,
  })
end

on_filetype("java", { textwidth = 132 })
on_filetype("make", { expandtab = false })
on_filetype({ "tex", "xml" }, { indentexpr = "" })
on_filetype({ "c", "cpp" }, { shiftwidth = 8, tabstop = 8, expandtab = false })
on_filetype({ "sh", "cmake", "lua" }, { shiftwidth = 2, tabstop = 2, expandtab = true })

local spdx = vim.api.nvim_create_augroup("SpdxHeader", { clear = true })

local function add_spdx(args)
  local name = vim.api.nvim_buf_get_name(args.buf)

  -- Only brand-new files: skip existing files on disk
  if name == "" or vim.fn.filereadable(name) == 1 then
    return
  end

  -- Skip if the header is already there
  local first = vim.api.nvim_buf_get_lines(args.buf, 0, 1, false)[1] or ""
  if first:find("SPDX%-License%-Identifier") then
    return
  end

  local ext = vim.fn.fnamemodify(name, ":e")
  local line

  if ext == "h" or ext == "hpp" then
    line = "/* SPDX-License-Identifier: MIT */"
  elseif ext == "c" or ext == "cc" or ext == "cpp" then
    line = "// SPDX-License-Identifier: MIT"
  else
    return
  end

  vim.api.nvim_buf_set_lines(args.buf, 0, 0, false, { line, "" })
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = spdx,
  pattern = { "*.c", "*.h", "*.cc", "*.cpp", "*.hpp" },
  callback = add_spdx,
})
