local plugins = {
  gh 'nvim-lua/plenary.nvim',
  gh 'nvim-telescope/telescope.nvim',
  gh 'nvim-telescope/telescope-ui-select.nvim',
}
if vim.fn.executable 'make' == 1 then
  table.insert(plugins, gh 'nvim-telescope/telescope-fzf-native.nvim')
end
vim.pack.add(plugins)

-- Search hidden files too, but never descend into .git.
local function find_command(opts)
  local cmd = { 'fd', '--type', 'f', '--color', 'never', '--hidden', '--exclude', '.git' }
  if opts.no_ignore then table.insert(cmd, '--no-ignore') end
  return cmd
end

require('telescope').setup {
  defaults = {
    vimgrep_arguments = {
      'rg',
      '--color=never',
      '--no-heading',
      '--with-filename',
      '--line-number',
      '--column',
      '--smart-case',
      '--hidden',
      '--glob=!**/.git/*',
    },
  },
  pickers = {
    find_files = { find_command = find_command },
  },
  extensions = {
    ['ui-select'] = { require('telescope.themes').get_dropdown() },
  },
}

pcall(require('telescope').load_extension, 'fzf')
pcall(require('telescope').load_extension, 'ui-select')

local builtin = require 'telescope.builtin'

vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Find buffers' })
vim.keymap.set('n', '<leader>fr', builtin.oldfiles, { desc = 'Recent files' })
vim.keymap.set({ 'n', 'v' }, '<leader>fw', builtin.grep_string, { desc = 'Grep word' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Help tags' })
vim.keymap.set('n', '<leader>fk', builtin.keymaps, { desc = 'Keymaps' })
vim.keymap.set('n', '<leader>fn', function()
  builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true }
end, { desc = 'Find nvim config' })
vim.keymap.set('n', '<leader>/', function()
  builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown { winblend = 10, previewer = false })
end, { desc = 'Fuzzy in buffer' })

-- Same pickers, but ignoring .gitignore/.ignore so build output and other
-- ignored files (logs, generated .txt, ...) are reachable when you need them.
vim.keymap.set('n', '<leader>fa', function()
  builtin.find_files { no_ignore = true, prompt_title = 'Find Files (incl. ignored)' }
end, { desc = 'Find files (incl. ignored)' })
vim.keymap.set('n', '<leader>fG', function()
  builtin.live_grep { additional_args = { '--no-ignore' }, prompt_title = 'Live Grep (incl. ignored)' }
end, { desc = 'Live grep (incl. ignored)' })
