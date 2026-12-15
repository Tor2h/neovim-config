-- autocmd
--------------------------------------------------------------------------------
-- Highlight yanked and put text
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight yanked/put text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Reload buffers changed on disk (e.g. by Copilot CLI)
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'TermLeave' }, {
  desc = 'Check for external file changes',
  group = vim.api.nvim_create_augroup('auto-checktime', { clear = true }),
  callback = function()
    if vim.fn.getcmdwintype() == '' then
      vim.cmd.checktime()
    end
  end,
})
