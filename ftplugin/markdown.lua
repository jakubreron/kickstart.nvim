-- link targets are concealed (shown on the cursor line), headings fold (open by default) and spelling is checked
vim.wo.conceallevel = 2
vim.wo.foldmethod = 'expr'
vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.wo.foldlevel = 99
vim.wo.spell = true

-- toggles the checkbox of the list item on the current line; a list item without one gets an empty box
vim.keymap.set('n', '<C-Space>', function()
  local line = vim.api.nvim_get_current_line()
  local new, n = line:gsub('^(%s*[-*+] )%[ %]', '%1[X]', 1)
  if n == 0 then new, n = line:gsub('^(%s*[-*+] )%[[xX]%]', '%1[ ]', 1) end
  if n == 0 then new = line:gsub('^(%s*[-*+] )', '%1[ ] ', 1) end
  vim.api.nvim_set_current_line(new)
end, { buffer = true, desc = 'toggle checkbox' })
