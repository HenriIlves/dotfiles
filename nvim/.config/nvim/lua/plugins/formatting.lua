vim.pack.add { gh 'stevearc/conform.nvim' }

require('conform').setup {
  formatters_by_ft = {
    javascript = { 'prettier' },
    typescript = { 'prettier' },
    javascriptreact = { 'prettier' },
    typescriptreact = { 'prettier' },
    html = { 'prettier' },
    css = { 'prettier' },
    json = { 'prettier' },
    lua = { 'stylua' },
    python = { 'ruff_format' },
    c = { 'clang_format' },
    java = { 'google-java-format' },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_format = 'fallback',
  },
}

vim.keymap.set({ 'n', 'v' }, '<leader>lf', function()
  require('conform').format { async = true, lsp_format = 'fallback' }
end, { desc = 'Format' })
