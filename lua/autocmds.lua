vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op() end,
})

-- NOTE: performance settings
vim.api.nvim_create_autocmd({ 'BufReadPre' }, {
  pattern = { '*/node_modules/*' },
  callback = function(event)
    vim.diagnostic.enable(false, { bufnr = event.buf })

    vim.bo[event.buf].readonly = true
    vim.bo[event.buf].undolevels = 10

    vim.opt_local.undofile = false
    vim.opt_local.syntax = 'off'
    vim.opt_local.foldenable = false
    vim.opt_local.list = false
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'markdown', 'text', 'vimwiki' },
  command = 'setlocal spell',
})

-- NOTE: a session restores terminals as new processes; a restored claude is a second instance that claudecode.nvim does not manage
vim.api.nvim_create_autocmd('SessionLoadPost', {
  desc = 'wipe the claude terminal a session restores, keep the other terminals',
  group = vim.api.nvim_create_augroup('wipe-restored-claude', { clear = true }),
  callback = function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].buftype == 'terminal' and vim.api.nvim_buf_get_name(buf):match('claude$') then
        vim.api.nvim_buf_delete(buf, { force = true })
      end
    end
  end,
})
