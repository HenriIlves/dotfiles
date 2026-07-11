vim.pack.add { gh 'folke/tokyonight.nvim' }
require('tokyonight').setup {
  transparent = true,
  styles = {
    comments = { italic = false },
    sidebars = 'transparent',
    floats = 'transparent',
  },
}
vim.cmd.colorscheme 'tokyonight-night'
