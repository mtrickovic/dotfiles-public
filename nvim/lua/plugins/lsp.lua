return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "p00f/clangd_extensions.nvim",
    },
    config = function()
      local lspconfig = require("lspconfig")
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- 1. Initialize Mason base
      require("mason").setup()

      -- 2. Initialize Mason-LSPconfig
      require("mason-lspconfig").setup({
          ensure_installed = { "clangd" },
          handlers = {
            function(server_name)
              lspconfig[server_name].setup({
                capabilities = capabilities,
              })
            end,
            -- override just for clangd
            ["clangd"] = function()
              require("clangd_extensions").setup({
                server = { capabilities = capabilities, },
                extensions = {
                  inlay_hints = {
                    inline = true,
                    only_current_line = false,
                    show_parameter_hints = true,
                  },
                  ast = {
                    role_icons = {
                      type = "🄣",
                      declaration = "🄓",
                      expression = "🄔",
                      specifier = "🄢",
                      statement = "🄚",
                      ["template argument"] = "🄣",
                    },
                  },
                },
              })
            end,
          },
        })

      -- Global LSP Keymaps (Optional but highly recommended)
      vim.keymap.set(
        'n', 'gd',
        vim.lsp.buf.definition,
        { desc = "Go to definition" }
      )
      vim.keymap.set(
        'n', 'gD',
        vim.lsp.buf.declaration,
        { desc = "Go to declaration" }
      )
      vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = "Hover docs" })
      vim.keymap.set(
        'n', '<leader>rn',
        vim.lsp.buf.rename,
        { desc = "Rename symbol" }
      )
      vim.keymap.set(
        'n', '<leader>ca',
        vim.lsp.buf.code_action,
        { desc = "Code action" }
      )
    end,
  },
}
