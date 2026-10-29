vim.loader.enable()

require 'core.options'
require 'core.keymaps'
require 'core.autocmds'

_G.gh = function(repo)
  return 'https://github.com/' .. repo
end

vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end

    if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
      local result = vim.system({ 'make' }, { cwd = ev.data.path }):wait()
      if result.code ~= 0 then
        vim.notify(('Build failed for %s:\n%s'):format(name, result.stderr or ''), vim.log.levels.ERROR)
      end
      return
    end

    if name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
      return
    end
  end,
})

require 'plugins.colorscheme'
require 'plugins.navigation'
require 'plugins.ui'
require 'plugins.statusline'
require 'plugins.telescope'
require 'plugins.git'
require 'plugins.filetree'
require 'plugins.treesitter'
require 'plugins.latex'
require 'plugins.lsp'
require 'plugins.rust'
require 'plugins.completion'
require 'plugins.formatting'
require 'plugins.linting'
