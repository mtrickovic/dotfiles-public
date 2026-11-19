-- Lualine configuration.
-- Usage (from the lualine.nvim plugin spec):
--   require("config.lualine").setup()

local M = {}

-- Markers used to detect a project root. Keep these focused on actual
-- project/build roots; a generic "lua" directory can incorrectly identify
-- a nested source directory as the project root.
local root_patterns = {
  ".git",
  "CMakeLists.txt",
  "Makefile",
  "makefile",
  "Cargo.toml",
  "go.mod",
  "package.json",
  "pyproject.toml",
  "compile_commands.json",
  ".clang-format",
}

local function normalize(path)
  if not path or path == "" then
    return ""
  end

  path = vim.fn.fnamemodify(path, ":p")
  path = vim.uv.fs_realpath(path) or path

  -- Keep filesystem roots intact while removing other trailing separators.
  local sep = package.config:sub(1, 1)
  if path ~= sep then
    path = path:gsub("[\\/]+$", "")
  end

  if vim.fn.has("win32") == 1 then
    path = path:lower()
  end

  return path
end

local function cwd()
  return normalize(vim.uv.cwd() or vim.fn.getcwd())
end

local function project_root()
  local name = vim.api.nvim_buf_get_name(0)
  local start = name ~= "" and vim.fs.dirname(name) or cwd()

  local marker = vim.fs.find(root_patterns, {
    path = start,
    upward = true,
  })[1]

  if marker then
    return normalize(vim.fs.dirname(marker))
  end

  return cwd()
end

local function is_inside(path, parent)
  if path == parent then
    return true
  end

  local sep = package.config:sub(1, 1)
  return path:sub(1, #parent + 1) == parent .. sep
end

---Display a compact path relative to the project root or current directory.
---@param opts? { relative?: "root"|"cwd", length?: number, directory_hl?: string, filename_hl?: string, modified_hl?: string, modified_sign?: string, readonly_icon?: string }
function M.pretty_path(opts)
  opts = vim.tbl_deep_extend("force", {
    relative = "root",
    length = 4,
    directory_hl = "Comment",
    filename_hl = "Bold",
    modified_hl = "DiagnosticWarn",
    modified_sign = " ●",
    readonly_icon = " 󰌾",
  }, opts or {})

  return function(self)
    local full_path = vim.api.nvim_buf_get_name(0)

    if full_path == "" then
      return "[No Name]"
    end

    -- Special buffers (terminal, help, etc.) should not be treated as paths.
    if vim.bo.buftype ~= "" then
      return vim.fn.expand("%")
    end

    local path = normalize(full_path)
    local base = opts.relative == "cwd" and cwd() or project_root()

    if is_inside(path, base) then
      path = path:sub(#base + 1):gsub("^[\\/]+", "")
    else
      -- Files outside the selected root remain recognizable.
      path = vim.fn.fnamemodify(full_path, ":~")
    end

    local sep = package.config:sub(1, 1)
    local parts = vim.split(path, "[\\/]", { trimempty = true })

    if #parts == 0 then
      return vim.fn.fnamemodify(full_path, ":t")
    end

    -- length is the maximum number of visible path segments. A value of 0
    -- disables truncation.
    if opts.length > 0 and #parts > opts.length then
      local compact = { parts[1], "…" }
      for i = #parts - opts.length + 2, #parts do
        compact[#compact + 1] = parts[i]
      end
      parts = compact
    end

    local filename = parts[#parts]
    local directory = ""
    if #parts > 1 then
      directory = table.concat(vim.list_slice(parts, 1, #parts - 1), sep) .. sep
    end

    local section = (self and self.options and self.options.section) or "c"
    local normal_hl = "lualine_" .. section .. "_normal"

    if directory ~= "" and opts.directory_hl and opts.directory_hl ~= "" then
      directory = "%#" .. opts.directory_hl .. "#" .. directory .. "%#" .. normal_hl .. "#"
    end

    local modified = vim.bo.modified
    local readonly = vim.bo.readonly or not vim.bo.modifiable
    local filename_hl = modified and opts.modified_hl or opts.filename_hl

    if filename_hl and filename_hl ~= "" then
      filename = "%#" .. filename_hl .. "#" .. filename .. "%#" .. normal_hl .. "#"
    end

    local result = directory .. filename

    if modified and opts.modified_sign ~= "" then
      result = result .. opts.modified_sign
    end

    if readonly then
      result = result .. opts.readonly_icon
    end

    return result
  end
end

---Show the project root name when it provides useful context.
---@param opts? { icon?: string, show_when_cwd?: boolean, color?: table|fun():table }
function M.root_dir(opts)
  opts = vim.tbl_deep_extend("force", {
    icon = "󱉭",
    show_when_cwd = false,
    color = { gui = "bold" },
  }, opts or {})

  local function root_name()
    local root = project_root()
    if root == "" then
      return nil
    end

    if not opts.show_when_cwd and root == cwd() then
      return nil
    end

    return vim.fs.basename(root)
  end

  return {
    function()
      local name = root_name()
      return name and (opts.icon .. " " .. name) or ""
    end,
    cond = function()
      return root_name() ~= nil
    end,
    color = opts.color,
  }
end

---Show the register currently being recorded into.
---@param opts? { icon?: string, color?: table|fun():table }
function M.macro_recording(opts)
  opts = vim.tbl_deep_extend("force", {
    icon = "󰑋",
    color = { fg = "#f38ba8", gui = "bold" },
  }, opts or {})

  return {
    function()
      return opts.icon .. " " .. vim.fn.reg_recording()
    end,
    cond = function()
      return vim.fn.reg_recording() ~= ""
    end,
    color = opts.color,
  }
end

-- Lualine setup options.
M.options = {
  options = {
    theme = "auto",
    globalstatus = true,
    icons_enabled = true,
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    disabled_filetypes = {
      statusline = { "NvimTree", "alpha", "dashboard" },
    },
    always_divide_middle = true,
    refresh = {
      statusline = 1000,
      tabline = 1000,
      winbar = 1000,
      refresh_time = 16,
      events = {
        "WinEnter",
        "BufEnter",
        "BufWritePost",
        "CursorMoved",
        "CursorMovedI",
        "ModeChanged",
        "DiagnosticChanged",
        "RecordingEnter",
        "RecordingLeave",
      },
    },
  },

  sections = {
    lualine_a = {
      {
        "mode",
        icon = "",
        fmt = function(str)
          return str:upper()
        end,
      },
    },

    lualine_b = {
      "branch",
      M.root_dir(),
    },

    lualine_c = {
      {
        M.pretty_path({
          relative = "root",
          length = 4,
        }),
      },
    },

    lualine_x = {
      M.macro_recording(),

      {
        "diagnostics",
        sources = { "nvim_diagnostic" },
        sections = { "error", "warn", "info", "hint" },
        symbols = {
          error = " ",
          warn = " ",
          info = " ",
          hint = "󰌵 ",
        },
        colored = true,
        update_in_insert = false,
        always_visible = false,
      },

      {
        "diff",
        source = function()
          local gitsigns = vim.b.gitsigns_status_dict
          if gitsigns then
            return {
              added = gitsigns.added,
              modified = gitsigns.changed,
              removed = gitsigns.removed,
            }
          end
        end,
        symbols = {
          added = " ",
          modified = " ",
          removed = " ",
        },
        colored = true,
      },
    },

    lualine_y = {
      { "filetype", icon_only = false },
      "encoding",
      "fileformat",
    },

    lualine_z = {
      "progress",
      "location",
    },
  },

  extensions = {
    "nvim-tree",
    "quickfix",
    "fugitive",
  },
}

---Apply the lualine configuration. Call from the lualine.nvim plugin config.
function M.setup()
  require("lualine").setup(M.options)
end

return M
