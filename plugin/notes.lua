-- The notes are plain markdown in $NOTES_DIR; markdown-oxide (see lsp.lua) handles links, backlinks and renames
local notes = vim.env.NOTES_DIR

local function open(path) vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(notes, path))) end

-- Opens the diary entry `offset` days from the entry in the current buffer, or from today in any other buffer.
-- Noon keeps daylight-saving shifts from changing the date.
local function open_diary(offset)
  local y, m, d = vim.fs.basename(vim.api.nvim_buf_get_name(0)):match '^(%d%d%d%d)-(%d%d)-(%d%d)%.md$'
  local base = y and { year = tonumber(y), month = tonumber(m), day = tonumber(d) } or os.date '*t'
  local day = os.date('%Y-%m-%d', os.time { year = base.year, month = base.month, day = base.day + offset, hour = 12 })
  open('diary/' .. day .. '.md')
end

vim.keymap.set('n', '<leader>ww', function() open 'index.md' end, { desc = 'notes: index' })
vim.keymap.set('n', '<leader>wc', function() open('diary/' .. os.date '%Y-%m-%d' .. '.md') end, { desc = 'notes: diary [c]urrent day' })
vim.keymap.set('n', '<leader>wn', function() open_diary(1) end, { desc = 'notes: diary [n]ext day' })
vim.keymap.set('n', '<leader>wp', function() open_diary(-1) end, { desc = 'notes: diary [p]revious day' })
vim.keymap.set('n', '<leader>wl', function() require('snacks').picker.files { cwd = vim.fs.joinpath(notes, 'diary'), matcher = { sort_empty = true }, sort = { fields = { 'score:desc', 'file:desc' } } } end, { desc = 'notes: diary [l]ist, newest first' })
vim.keymap.set('n', '<leader>wf', function() require('snacks').picker.files { cwd = notes } end, { desc = 'notes: [f]ile' })
vim.keymap.set('n', '<leader>wt', function() require('snacks').picker.grep { cwd = notes } end, { desc = 'notes: [t]ext' })

vim.api.nvim_create_autocmd('BufNewFile', {
  desc = 'template for a new diary entry',
  pattern = vim.fs.joinpath(notes, 'diary', '*.md'),
  callback = function(event)
    local filename = vim.fn.fnamemodify(event.file, ':t:r')
    local y, m, d = filename:match '(%d%d%d%d)-(%d%d)-(%d%d)'
    local week_num = os.date('%V', os.time { year = y, month = m, day = d })

    vim.api.nvim_buf_set_lines(0, 0, -1, false, {
      '# ' .. filename .. ', Week ' .. week_num,
      '',
      '## To do',
      '',
      '### HTMA',
      '',
      '* [ ] ',
    })
  end,
})

-- toggles the checkbox of the list item on the current line; a list item without one gets an empty box
local function toggle_checkbox()
  local line = vim.api.nvim_get_current_line()
  local new, n = line:gsub('^(%s*[-*+] )%[ %]', '%1[x]', 1)
  if n == 0 then new, n = line:gsub('^(%s*[-*+] )%[[xX]%]', '%1[ ]', 1) end
  if n == 0 then new = line:gsub('^(%s*[-*+] )', '%1[ ] ', 1) end
  vim.api.nvim_set_current_line(new)
end

vim.api.nvim_create_autocmd('FileType', {
  desc = 'toggle checkboxes with <C-Space>',
  pattern = 'markdown',
  callback = function(event) vim.keymap.set('n', '<C-Space>', toggle_checkbox, { buffer = event.buf, desc = 'toggle checkbox' }) end,
})
