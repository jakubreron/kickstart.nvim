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
