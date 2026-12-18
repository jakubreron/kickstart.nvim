-- claudecode.nvim hardcodes dark tints for its inline diff, unreadable on a light colorscheme. Its
-- own groups are `default`, so defining them first wins.
local function set_inline_diff_highlights()
  local light = vim.o.background == 'light'
  vim.api.nvim_set_hl(0, 'ClaudeCodeInlineDiffAdd', { bg = light and '#e6efc8' or '#2a4a2a' })
  vim.api.nvim_set_hl(0, 'ClaudeCodeInlineDiffDelete', { bg = light and '#f8d9d1' or '#4a2a2a', strikethrough = true })
  vim.api.nvim_set_hl(0, 'ClaudeCodeInlineDiffAddSign', { fg = light and '#79740e' or '#98c379' })
  vim.api.nvim_set_hl(0, 'ClaudeCodeInlineDiffDeleteSign', { fg = light and '#9d0006' or '#e06c75' })
end

set_inline_diff_highlights()
vim.api.nvim_create_autocmd('ColorScheme', { callback = set_inline_diff_highlights })
