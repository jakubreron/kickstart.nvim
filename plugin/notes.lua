-- The notes are plain markdown in $NOTES_DIR; markdown-oxide (see lsp.lua) handles links, backlinks and renames
local notes = vim.env.NOTES_DIR

local function open(path) vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(notes, path))) end

-- Opens the diary entry `offset` days from today. Noon keeps daylight-saving shifts from changing the date.
local function open_diary(offset)
  local today = os.date '*t'
  open('diary/' .. os.date('%Y-%m-%d', os.time { year = today.year, month = today.month, day = today.day + offset, hour = 12 }) .. '.md')
end

vim.api.nvim_create_user_command('NotesIndex', function() open 'index.md' end, { desc = 'open the notes index' })
vim.keymap.set('n', '<leader>ww', function() open 'index.md' end, { desc = 'notes: index' })
vim.keymap.set('n', '<leader>wc', function() open_diary(0) end, { desc = 'notes: diary [c]urrent day' })
vim.keymap.set('n', '<leader>wn', function() open_diary(1) end, { desc = 'notes: diary [n]ext day' })
vim.keymap.set('n', '<leader>wp', function() open_diary(-1) end, { desc = 'notes: diary [p]revious day' })
vim.keymap.set('n', '<leader>wl', function() require('snacks').picker.files { cwd = vim.fs.joinpath(notes, 'diary'), matcher = { sort_empty = true }, sort = { fields = { 'score:desc', 'file:desc' } } } end, { desc = 'notes: diary [l]ist, newest first' })
vim.keymap.set('n', '<leader>wf', function() require('snacks').picker.files { cwd = notes } end, { desc = 'notes: [f]ile' })
vim.keymap.set('n', '<leader>wt', function() require('snacks').picker.grep { cwd = notes } end, { desc = 'notes: [t]ext' })

-- diary/diary.md lists every day by year and month, newest first; the ctx commands read the weeks from it
local function diary_index_lines()
  local days = {}
  for name in vim.fs.dir(vim.fs.joinpath(notes, 'diary')) do
    local y, m, d = name:match '^(%d%d%d%d)-(%d%d)-(%d%d)%.md$'
    if y then days[#days + 1] = { date = name:sub(1, 10), y = y, m = m, d = d } end
  end
  table.sort(days, function(a, b) return a.date > b.date end)

  local lines, year, month = { '# Diary' }, nil, nil
  for _, day in ipairs(days) do
    if day.y ~= year then
      year, month = day.y, nil
      vim.list_extend(lines, { '', '## ' .. year })
    end
    if day.m ~= month then
      month = day.m
      vim.list_extend(lines, { '', '### ' .. os.date('%B', os.time { year = day.y, month = day.m, day = 1 }), '' })
    end
    local week = tonumber(os.date('%V', os.time { year = day.y, month = day.m, day = day.d, hour = 12 }))
    lines[#lines + 1] = ('* [%s, Week %d](%s)'):format(day.date, week, day.date)
  end
  return lines
end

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

    -- the new day is on disk once it is saved: list it in the diary index
    vim.api.nvim_create_autocmd('BufWritePost', {
      buffer = event.buf,
      once = true,
      callback = function() vim.fn.writefile(diary_index_lines(), vim.fs.joinpath(notes, 'diary', 'diary.md')) end,
    })
  end,
})

-- toggles the checkbox of the list item on the current line; a list item without one gets an empty box
local function toggle_checkbox()
  local line = vim.api.nvim_get_current_line()
  local new, n = line:gsub('^(%s*[-*+] )%[ %]', '%1[X]', 1)
  if n == 0 then new, n = line:gsub('^(%s*[-*+] )%[[xX]%]', '%1[ ]', 1) end
  if n == 0 then new = line:gsub('^(%s*[-*+] )', '%1[ ] ', 1) end
  vim.api.nvim_set_current_line(new)
end

vim.api.nvim_create_autocmd('FileType', {
  desc = 'toggle checkboxes with <C-Space>',
  pattern = 'markdown',
  callback = function(event) vim.keymap.set('n', '<C-Space>', toggle_checkbox, { buffer = event.buf, desc = 'toggle checkbox' }) end,
})

vim.api.nvim_create_autocmd('FileType', {
  desc = 'in the notes, link targets are concealed (shown on the cursor line) and headings fold, open by default',
  pattern = 'markdown',
  callback = function(event)
    if not vim.startswith(vim.api.nvim_buf_get_name(event.buf), notes .. '/') then return end
    vim.wo.conceallevel = 2
    vim.wo.foldmethod = 'expr'
    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.wo.foldlevel = 99
  end,
})
