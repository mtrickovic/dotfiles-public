local M = {}

-- Constants (nr2char avoids invisible private-use glyphs in the source)
local SOLID_LEFT_ARROW = vim.fn.nr2char(0xe0ba) -- nf-ple-lower_right_triangle
local SOLID_RIGHT_ARROW = vim.fn.nr2char(0xe0b8) -- nf-ple-lower_left_triangle
local MAX_NAME_LENGTH = 20
local TRUNCATE_TO = 17
local FLAVOR = "frappe"

local augroup = vim.api.nvim_create_augroup("CustomTabline", { clear = true })

---Define highlight groups from the catppuccin palette
local function apply_highlights()
	local ok, palettes = pcall(require, "catppuccin.palettes")
	if not ok then
		vim.notify("tabline: catppuccin.palettes not found", vim.log.levels.WARN)
		return
	end
	local c = palettes.get_palette(FLAVOR)

	-- Active tab: yellow background, dark text
	vim.api.nvim_set_hl(0, "TabLineActive", { fg = c.crust, bg = c.yellow, bold = true })
	-- Inactive tab: surface background, muted text
	vim.api.nvim_set_hl(0, "TabLineInactive", { fg = c.subtext0, bg = c.surface0 })
	-- Triangles: foreground matches the tab, background stays transparent
	vim.api.nvim_set_hl(0, "TabLineSepActive", { fg = c.yellow, bg = "NONE" })
	vim.api.nvim_set_hl(0, "TabLineSepInactive", { fg = c.surface0, bg = "NONE" })
	-- Fill area (transparent)
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "NONE" })
end

---Get file icon (nvim-web-devicons, then MiniIcons, then nothing)
---@param filename string
---@return string icon
local function get_icon(filename)
	local ok, devicons = pcall(require, "nvim-web-devicons")
	if ok then
		local icon = devicons.get_icon(filename, vim.fn.fnamemodify(filename, ":e"), { default = true })
		return icon or ""
	end
	if MiniIcons and MiniIcons.get then
		return (MiniIcons.get("file", filename))
	end
	return ""
end

---Get display name and icon for a buffer
---@param bufnr number
---@return string name, string icon
local function get_buf_info(bufnr)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local buftype = vim.bo[bufnr].buftype
	local filetype = vim.bo[bufnr].filetype

	if buftype == "terminal" then
		return "[Terminal]", ""
	end

	if filetype == "oil" then
		local dir = bufname:gsub("^oil://", "")
		dir = vim.fn.fnamemodify(dir, ":~")
		if #dir > MAX_NAME_LENGTH then
			dir = "…" .. dir:sub(-TRUNCATE_TO)
		end
		return dir, ""
	end

	if bufname == "" then
		return "[No Name]", ""
	end

	local filename = vim.fn.fnamemodify(bufname, ":t")
	local icon = get_icon(filename)

	if #filename > MAX_NAME_LENGTH then
		filename = filename:sub(1, TRUNCATE_TO) .. "…"
	end

	return filename, icon
end

---Render a single tab
---@param tabnr number
---@param is_active boolean
---@return string
local function render_tab(tabnr, is_active)
	local buflist = vim.fn.tabpagebuflist(tabnr)
	local winnr = vim.fn.tabpagewinnr(tabnr)
	local bufnr = buflist[winnr]

	if not bufnr then
		return ""
	end

	local filename, icon = get_buf_info(bufnr)
	local modified = vim.bo[bufnr].modified

	local title = "   " .. icon .. " " .. filename
	if modified then
		title = "   [+] " .. icon .. " " .. filename
	end
	title = title .. "   "

	local tab_hl = is_active and "%#TabLineActive#" or "%#TabLineInactive#"
	local sep_hl = is_active and "%#TabLineSepActive#" or "%#TabLineSepInactive#"

	-- %<n>T makes the tab clickable
	return string.format("%%%dT%s%s%s%s%s%s%%T", tabnr, sep_hl, SOLID_LEFT_ARROW, tab_hl, title, sep_hl, SOLID_RIGHT_ARROW)
end

---Render the complete tabline (called via v:lua from 'tabline')
---@return string
function M.render()
	local ok, result = pcall(function()
		local parts = {}
		local current_tab = vim.fn.tabpagenr()
		local tab_count = vim.fn.tabpagenr("$")

		for tabnr = 1, tab_count do
			parts[#parts + 1] = render_tab(tabnr, tabnr == current_tab)
		end

		return table.concat(parts) .. "%#TabLineFill#"
	end)

	if not ok then
		return "%#TabLineFill#"
	end
	return result
end

---Enable the tabline: highlights, re-apply on colorscheme change, set options
function M.setup()
	apply_highlights()

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = augroup,
		callback = apply_highlights,
	})

	vim.o.showtabline = 2 -- always show
	vim.o.tabline = "%!v:lua.require'config.tabline'.render()"
end

return M
