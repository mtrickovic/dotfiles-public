return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "moon",
      transparent = true,
      on_colors = function(colors)
        colors.bg_statusline = colors.none
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavor = "frappe",
        integrations = {
          bufferline = true,
        }
      })

      -- vim.cmd.colorscheme("catppuccin-frappe")
    end
  },
  { "rose-pine/neovim", name = "rose-pine" },
  { "rebelot/kanagawa.nvim" },
  {
    "craftzdog/solarized-osaka.nvim",
    lazy = true,
    opts = {
      transparent = false,
      terminal_colors = true,
    },
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = { char = "|" },
      scope = {
        enabled = true,
        show_start = true,
        show_end = false,
        highlight = { "Function", "Label" }, -- ties scope color to treesitter captures
      },
      exclude = {
        filetypes = { "help", "alpha", "dashboard", "neo-tree", "Trouble", "lazy", "oil" },
      },
    },
  },
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
    },
    opts = {
      cmdline = {
        enabled = true,
        view = "cmdline_popup", -- floating popup instead of bottom line
      },
      messages = {
        enabled = true, -- keep this off unless you also want popup messages/notifcations
      },
      popupmenu = {
        enabled = true, -- wildmenu completion also becomes a popup
      },
    },
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      dashboard = { enabled = true },
      notifier = { enabled = true },
      quickfile = { enabled = true },
      statuscolumn = { enabled = true },
      words = { enabled = true },
      zen = { enabled = true },
      lazygit = { enabled = true },
    },
    keys = {
      { "<leader>z",  function() Snacks.zen() end,              desc = "Toggle Zen Mode" },
      { "<leader>Z",  function() Snacks.zen.zoom() end,          desc = "Toggle Zoom" },
      { "<leader>gg", function() Snacks.lazygit() end,           desc = "Lazygit" },
      { "<leader>n",  function() Snacks.notifier.show_history() end, desc = "Notification History" },
      { "<leader>bd", function() Snacks.bufdelete() end,         desc = "Delete Buffer" },
      { "<leader>.",  function() Snacks.scratch() end,           desc = "Toggle Scratch Buffer" },
    },
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 300,
    },
    config = function(_, opts)
      local wk = require("which-key")
      wk.setup(opts)
      wk.add({
        -- groups
        { "<leader>f", group = "find" },    -- telescope
        { "<leader>g", group = "git" },     -- gitsigns
        { "<leader>m", group = "markdown" },-- peek.nvim
        { "<leader>t", group = "toggle" },  -- terminal/toggles

        -- telescope (find group)
        { "<leader>ff", desc = "Find files" },
        { "<leader>fg", desc = "Live grep" },
        { "<leader>fb", desc = "Find buffers" },
        { "<leader>ft", desc = "Theme switcher" },

        -- LSP (top-level, not grouped — leave as-is or fold under a "code"/"l"
        -- group later)
        { "<leader>rn", desc = "LSP rename" },
        { "<leader>ca", desc = "LSP code action" },

        -- explore (single key, top-level)
        { "<leader>e", desc = "Toggle file tree (nvim-tree)" },

        -- markdown (peek.nvim)
        { "<leader>mp", desc = "Peek open" },
        { "<leader>mc", desc = "Peek close" },

        -- gitsigns
        { "<leader>gs", desc = "Stage hunk" },
        { "<leader>gr", desc = "Reset hunk" },
        { "<leader>gp", desc = "Preview hunk" },
        { "<leader>gb", desc = "Toggle line blame" },
        { "<leader>gd", desc = "Diff this" },

        -- toggle
        { "<leader>tt", desc = "Open terminal in new tab" },

        -- additional
        { "<leader>c", group = "code/cmake" },
        { "<leader>cc", desc = "CMake configure" },
        { "<leader>cb", desc = "CMake build" },
        { "<leader>cr", desc = "CMake run" },
        { "<leader>cd", desc = "CMake debug" },
        { "<leader>cs", desc = "CMake select build type" },
        { "<leader>tf", desc = "Terminal (float)" },
        { "<leader>th", desc = "Terminal (horizontal)" },
        { "<leader>tv", desc = "Terminal (vertical)" },
      })
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("config.lualine").setup()
      require("config.tabline").setup()
    end,
  },
}
