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
  -- LaTeX formatters reflow hand-aligned tabular blocks and are slow on long
  -- documents, so .tex is left alone. .bib still formats: texlab's bibtex
  -- formatter is built in, fast, and safe.
  format_on_save = function(bufnr)
    if vim.bo[bufnr].filetype == 'tex' then return nil end
    return { timeout_ms = 500, lsp_format = 'fallback' }
  end,
}

vim.keymap.set({ 'n', 'v' }, '<leader>lf', function()
  require('conform').format { async = true, lsp_format = 'fallback' }
end, { desc = 'Format' })
