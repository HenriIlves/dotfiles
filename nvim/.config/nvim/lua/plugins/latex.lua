-- Every vimtex setting must be assigned before vim.pack.add loads the plugin below.
vim.g.tex_flavor = 'latex'

-- On macOS `zathura_simple` behaves identically to `zathura`: the latter's _exists()
-- check goes through xdotool, which is X11-only, so it always misses and vimtex
-- restarts the viewer anyway. Reusing the open window is zathura's own job, over dbus.
vim.g.vimtex_view_method = 'zathura_simple'
vim.g.vimtex_view_forward_search_on_start = 1

vim.g.vimtex_compiler_method = 'latexmk'
vim.g.vimtex_compiler_latexmk = {
  out_dir = 'build',
  options = {
    '-verbose',
    '-file-line-error',
    '-synctex=1',
    '-interaction=nonstopmode',
  },
}

-- Open the quickfix list on errors, but keep the cursor in the document.
vim.g.vimtex_quickfix_mode = 2

-- mapleader and maplocalleader are both <Space>, so vimtex's default <localleader>l
-- prefix would land on top of the <leader>l LSP maps in plugins/lsp.lua.
-- <Space>tl compile, <Space>tv view, <Space>tt toc, <Space>te errors.
vim.g.vimtex_mappings_prefix = '<localleader>t'

vim.pack.add { gh 'lervag/vimtex' }

-- conceallevel is 0 globally; raising it only where vimtex renders math.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('vimtex-conceal', { clear = true }),
  pattern = 'tex',
  callback = function() vim.wo.conceallevel = 2 end,
})
