vim.pack.add { 'https://github.com/tpope/vim-obsession' }

vim.keymap.set('n', '<leader>ot', '<cmd>Obsession<cr>', { desc = '[t]rack session' })
vim.keymap.set('n', '<leader>oT', ':Obsession Session-.vim<Left><Left><Left><Left>', { desc = '[T]rack custom session' })
vim.keymap.set('n', '<leader>os', '<cmd>source Session.vim<cr>', { desc = '[s]ource session' })
vim.keymap.set('n', '<leader>oS', ':source Session-', { desc = '[S]ource custom session' })

-- NOTE: mksession can only keep all terminals or none, so a claude terminal is written to Session.vim and dropped when it is loaded
vim.api.nvim_create_autocmd('SessionLoadPost', {
  desc = "don't restore the claude terminal a session saved, keep the other terminals",
  group = vim.api.nvim_create_augroup('wipe-restored-claude', { clear = true }),
  callback = function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      -- the name, not the buffer type: a restored terminal is not a terminal yet when this runs
      local cmd = vim.api.nvim_buf_get_name(buf):match '^term://.-//%d+:(%S+)'
      if cmd and vim.fs.basename(cmd) == 'claude' then vim.api.nvim_buf_delete(buf, { force = true }) end
    end
  end,
})
