vim.pack.add { gh 'j-hui/fidget.nvim' }
require('fidget').setup {}

vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

local servers = {
  ts_ls = {},
  basedpyright = {
    settings = {
      basedpyright = {
        analysis = { typeCheckingMode = 'standard' },
      },
    },
  },
  clangd = {},
  rust_analyzer = {
    settings = {
      ['rust-analyzer'] = {
        -- clippy instead of a plain `cargo check` on save. This is why rust
        -- needs no nvim-lint entry: the lints arrive as LSP diagnostics.
        check = { command = 'clippy' },
        inlayHints = {
          parameterHints = { enable = true },
          typeHints = { enable = true },
        },
      },
    },
  },
  html = {},
  cssls = {},
  texlab = {
    settings = {
      texlab = {
        -- vimtex drives compilation and synctex; texlab is here for
        -- \cite{}, \ref{} and package completion only.
        build = { onSave = false },
        forwardSearch = { executable = '' },
        chktex = { onOpenAndSave = true, onEdit = false },
        -- MacTeX ships latexindent without its File::HomeDir perl dep, so it
        -- cannot run; see installation.txt to enable it. texlab's bibtex
        -- formatter is built in and needs no perl.
        latexFormatter = 'none',
        bibtexFormatter = 'texlab',
      },
    },
  },
  jdtls = {},
  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false
      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if path ~= vim.fn.stdpath 'config'
          and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
        then
          return
        end
      end
      client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua or {}, {
        runtime = { version = 'LuaJIT' },
        workspace = {
          checkThirdParty = false,
          library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
            '${3rd}/luv/library',
          }),
        },
      })
    end,
    settings = { Lua = { format = { enable = false } } },
  },
}

-- rust-analyzer ships with the rustup toolchain and must match it. Mason's
-- standalone copy would shadow the rustup proxy on PATH and ignore per-project
-- rust-toolchain.toml pins, so it comes from `rustup component add` instead.
local mason_skip = { rust_analyzer = true }

require('mason').setup {}
require('mason-lspconfig').setup {
  ensure_installed = vim.tbl_filter(function(name) return not mason_skip[name] end, vim.tbl_keys(servers)),
}
require('mason-tool-installer').setup {
  ensure_installed = {
    'prettier',
    'stylua',
    'ruff',
    'clang-format',
    'google-java-format',
    'eslint_d',
    'selene',
  },
}

for name, config in pairs(servers) do
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local buf = event.buf
    local client = vim.lsp.get_client_by_id(event.data.client_id)

    local function map(keys, func, desc, mode, extra_opts)
      local opts = vim.tbl_extend('force', { buffer = buf, desc = desc }, extra_opts or {})
      vim.keymap.set(mode or 'n', keys, func, opts)
    end

    local builtin = require 'telescope.builtin'

    map('gd', builtin.lsp_definitions, 'Go to definition', 'n', { nowait = true })
    map('gr', builtin.lsp_references, 'Go to references', 'n', { nowait = true })
    map('gi', builtin.lsp_implementations, 'Go to implementation', 'n', { nowait = true })
    map('gt', builtin.lsp_type_definitions, 'Go to type definition', 'n', { nowait = true })
    map('gD', vim.lsp.buf.declaration, 'Go to declaration')
    map('gO', builtin.lsp_document_symbols, 'Document symbols')
    map('gW', builtin.lsp_dynamic_workspace_symbols, 'Workspace symbols')
    map('<leader>lr', vim.lsp.buf.rename, 'Rename symbol')
    map('<leader>la', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })

    if client and client:supports_method('textDocument/documentHighlight', buf) then
      local hl_group = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = buf,
        group = hl_group,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = buf,
        group = hl_group,
        callback = vim.lsp.buf.clear_references,
      })
      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
        callback = function(ev)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = ev.buf }
        end,
      })
    end

    if client and client:supports_method('textDocument/inlayHint', buf) then
      map('<leader>li', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf })
      end, 'Toggle inlay hints')
    end
  end,
})
