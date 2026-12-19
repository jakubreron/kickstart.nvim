-- The wiki is plain markdown in $VIMWIKI_DIR; markdown-oxide (see lsp.lua) handles links, backlinks and renames
local wiki = vim.env.VIMWIKI_DIR

local function open(path) vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(wiki, path))) end

-- offset in days from today; noon keeps daylight-saving shifts from changing the date
local function open_diary(offset)
  local today = os.date '*t'
  open('diary/' .. os.date('%Y-%m-%d', os.time { year = today.year, month = today.month, day = today.day + offset, hour = 12 }) .. '.md')
end

vim.keymap.set('n', '<leader>ww', function() open 'index.md' end, { desc = '[w]iki index' })
vim.keymap.set('n', '<leader>wd', function() open_diary(0) end, { desc = '[w]iki [d]iary today' })
vim.keymap.set('n', '<leader>wy', function() open_diary(-1) end, { desc = '[w]iki diary [y]esterday' })
vim.keymap.set('n', '<leader>wn', function() open_diary(1) end, { desc = '[w]iki diary [n]ext day' })
vim.keymap.set('n', '<leader>wf', function() require('snacks').picker.files { cwd = wiki } end, { desc = '[w]iki [f]ind file' })
vim.keymap.set('n', '<leader>wg', function() require('snacks').picker.grep { cwd = wiki } end, { desc = '[w]iki [g]rep' })

vim.api.nvim_create_autocmd('BufNewFile', {
  desc = 'template for a new diary entry',
  pattern = vim.fs.joinpath(wiki, 'diary', '*.md'),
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
