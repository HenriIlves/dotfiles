vim.pack.add { { src = gh 'saecki/crates.nvim', version = 'stable' } }

require('crates').setup {
  -- crates.nvim runs an in-process language server for Cargo.toml, so version
  -- and feature completion arrives through blink's native 'lsp' source. This
  -- is why no blink.compat shim is needed: crates.nvim ships only an
  -- nvim-cmp source, but the LSP route bypasses it entirely.
  lsp = {
    enabled = true,
    actions = true,
    completion = true,
    hover = true,
  },
}

-- Buffer-local to Cargo.toml; <leader>c is the only free prefix.
vim.api.nvim_create_autocmd('BufRead', {
  group = vim.api.nvim_create_augroup('crates-keymaps', { clear = true }),
  pattern = 'Cargo.toml',
  callback = function(ev)
    local crates = require 'crates'
    local function map(keys, func, desc)
      vim.keymap.set('n', keys, func, { buffer = ev.buf, desc = desc })
    end

    map('<leader>ct', crates.toggle, 'Crates: toggle UI')
    map('<leader>cr', crates.reload, 'Crates: reload')
    map('<leader>cu', crates.upgrade_crate, 'Crates: upgrade crate')
    map('<leader>cU', crates.upgrade_all_crates, 'Crates: upgrade all')
    map('<leader>cd', crates.open_documentation, 'Crates: open docs')
    map('<leader>cR', crates.open_repository, 'Crates: open repository')
  end,
})
