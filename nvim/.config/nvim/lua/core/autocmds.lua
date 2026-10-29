-- Reload buffers changed outside of nvim (e.g. edits made by Claude in another terminal)
local group = vim.api.nvim_create_augroup('auto-reload-file', { clear = true })

vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'CursorHoldI', 'TermClose', 'TermLeave' }, {
  group = group,
  callback = function()
    -- checktime errors in command-line window and is pointless for non-file buffers
    if vim.fn.getcmdwintype() ~= '' then return end
    if vim.bo.buftype ~= '' then return end
    vim.cmd 'checktime'
  end,
})

vim.api.nvim_create_autocmd('FileChangedShellPost', {
  group = group,
  callback = function()
    vim.notify('File changed on disk, buffer reloaded', vim.log.levels.WARN)
  end,
})
