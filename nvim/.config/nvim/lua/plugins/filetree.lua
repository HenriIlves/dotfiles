vim.pack.add {
  { src = gh 'nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  gh 'nvim-lua/plenary.nvim',
  gh 'MunifTanjim/nui.nvim',
}

vim.keymap.set('n', '<leader>e', '<cmd>Neotree toggle<CR>', { desc = 'Toggle file tree' })

require('neo-tree').setup {
  filesystem = {
    filtered_items = {
      -- Dotfiles are shown; gitignored files stay dimmed-out behind `H`
      -- (toggle_hidden) so build output does not drown the tree.
      hide_dotfiles = false,
      hide_gitignored = true,
      hide_by_name = { '.DS_Store', 'thumbs.db', '.git' },
    },
    window = {
      mappings = { q = 'close_window' },
    },
  },
}
