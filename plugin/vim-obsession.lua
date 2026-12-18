vim.pack.add { 'https://github.com/tpope/vim-obsession' }

-- The session file lives in nvim's state dir, one per working directory. Obsession rewrites it on every
-- buffer change, and inside a project a dev server (Vite) watching the folder reloads the page each time.
local function session_file()
  local dir = vim.fn.stdpath 'state' .. '/sessions'
  vim.fn.mkdir(dir, 'p')
  return dir .. '/' .. vim.fn.getcwd():gsub('[/\\:]', '%%') .. '.vim'
end

vim.keymap.set('n', '<leader>ot', function()
  vim.cmd.Obsession(vim.fn.fnameescape(session_file()))
end, { desc = '[t]rack session' })
vim.keymap.set('n', '<leader>oT', ':Obsession Session-.vim<Left><Left><Left><Left>', { desc = '[T]rack custom session' })
vim.keymap.set('n', '<leader>os', function()
  vim.cmd.source(vim.fn.fnameescape(session_file()))
end, { desc = '[s]ource session' })
vim.keymap.set('n', '<leader>oS', ':source Session-', { desc = '[S]ource custom session' })

-- NOTE: a session restores terminals as new processes; a restored claude is a second instance that claudecode.nvim does not manage
vim.api.nvim_create_autocmd('SessionLoadPost', {
  desc = 'replace the claude terminal a session restores with a claudecode.nvim one that continues the last conversation, keep the other terminals',
  group = vim.api.nvim_create_augroup('wipe-restored-claude', { clear = true }),
  callback = function()
    local had_claude = false
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      -- the name, not the buffer type: a restored terminal is not a terminal yet when this runs
      if vim.api.nvim_buf_get_name(buf):match('^term://.*:claude$') then
        vim.api.nvim_buf_delete(buf, { force = true })
        had_claude = true
      end
    end
    if had_claude then vim.schedule(function() vim.cmd 'ClaudeCode --continue' end) end
  end,
})
