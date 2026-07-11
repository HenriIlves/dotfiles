vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '*' } }

require('blink.cmp').setup {
  keymap = { preset = 'default' },
  appearance = {
    nerd_font_variant = vim.g.have_nerd_font and 'mono' or 'none',
  },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },
  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
  },
  signature = { enabled = true },
}
