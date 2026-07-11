vim.pack.add { gh 'lewis6991/gitsigns.nvim' }

require('gitsigns').setup {
  on_attach = function(bufnr)
    local gs = require 'gitsigns'

    local function map(mode, l, r, opts)
      opts = vim.tbl_extend('force', { buffer = bufnr }, opts or {})
      vim.keymap.set(mode, l, r, opts)
    end

    map('n', ']h', gs.next_hunk, { desc = 'Next hunk' })
    map('n', '[h', gs.prev_hunk, { desc = 'Prev hunk' })
    map('n', '<leader>gs', gs.stage_hunk, { desc = 'Stage hunk' })
    map('v', '<leader>gs', function()
      gs.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, { desc = 'Stage hunk' })
    map('n', '<leader>gu', gs.undo_stage_hunk, { desc = 'Undo stage hunk' })
    map('n', '<leader>gS', gs.stage_buffer, { desc = 'Stage buffer' })
    map('n', '<leader>gr', gs.reset_hunk, { desc = 'Reset hunk' })
    map('n', '<leader>gp', gs.preview_hunk, { desc = 'Preview hunk' })
    map('n', '<leader>gb', gs.toggle_current_line_blame, { desc = 'Toggle blame' })
    map('n', '<leader>gd', gs.diffthis, { desc = 'Diff this' })
  end,
}
