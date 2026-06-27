return {
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {},
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "lua_ls",
        "ts_ls",
        "pyright",
        "rust_analyzer",
        "bashls",
        "jsonls",
        "html",
        "cssls",
      },
      -- mason-lspconfig v2 will auto-call vim.lsp.enable() for installed servers
      automatic_enable = true,
    },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      -- Keymaps set via autocmd so they apply to every attached LSP
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
          end
          map("gd",         vim.lsp.buf.definition,                                   "Go to Definition")
          map("gD",         vim.lsp.buf.declaration,                                  "Go to Declaration")
          map("gr",         vim.lsp.buf.references,                                   "Go to References")
          map("gi",         vim.lsp.buf.implementation,                               "Go to Implementation")
          map("K",          vim.lsp.buf.hover,                                        "Hover Documentation")
          map("<leader>rn", vim.lsp.buf.rename,                                       "Rename")
          map("<leader>ca", vim.lsp.buf.code_action,                                  "Code Action")
          map("<leader>ds", vim.lsp.buf.document_symbol,                              "Document Symbols")
          map("[d",         vim.diagnostic.goto_prev,                                 "Prev Diagnostic")
          map("]d",         vim.diagnostic.goto_next,                                 "Next Diagnostic")
          map("<leader>df", vim.diagnostic.open_float,                                "Diagnostic Float")
          map("<leader>lf", function() vim.lsp.buf.format({ async = true }) end,      "Format")
        end,
      })

      -- Set enhanced capabilities (cmp completions) for all servers
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      vim.lsp.config("*", { capabilities = capabilities })

      -- Server-specific settings
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false },
            telemetry = { enable = false },
          },
        },
      })

      -- Diagnostic display
      vim.diagnostic.config({
        virtual_text = { prefix = "●" },
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = "always" },
      })
    end,
  },
}
