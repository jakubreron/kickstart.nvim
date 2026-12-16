-- Tab label: icon and a short name (file, terminal program, oil directory) instead of the shortened full path
local function title(buf)
  local name = vim.fn.bufname(buf)
  local buftype = vim.bo[buf].buftype

  if buftype == 'terminal' then
    local program = name:match '^term://.*//%d+:(%S+)'
    return program and vim.fn.fnamemodify(program, ':t') or 'term'
  elseif buftype == 'help' then
    return 'help:' .. vim.fn.fnamemodify(name, ':t:r')
  elseif buftype == 'quickfix' then
    return 'quickfix'
  elseif vim.bo[buf].filetype == 'oil' then
    return vim.fn.fnamemodify((name:gsub('^oil://', '')), ':h:t') .. '/'
  elseif name == '' then
    return '[No Name]'
  end
  return vim.fn.fnamemodify(name, ':t')
end

local function icon(buf, label)
  local ok, devicons = pcall(require, 'nvim-web-devicons')
  if not ok then return '' end
  local name = vim.bo[buf].buftype == 'terminal' and 'zsh' or label
  return (devicons.get_icon(name, vim.fn.fnamemodify(name, ':e'), { default = true }) or '') .. ' '
end

function _G.tabline()
  local s = ''
  for i = 1, vim.fn.tabpagenr '$' do
    local buf = vim.fn.tabpagebuflist(i)[vim.fn.tabpagewinnr(i)]
    local label = title(buf)
    local modified = vim.bo[buf].modified and ' +' or ''
    local hl = i == vim.fn.tabpagenr() and '%#TabLineSel#' or '%#TabLine#'
    -- %{i}T ... %T makes the tab clickable
    s = s .. '%' .. i .. 'T' .. hl .. ' ' .. icon(buf, label) .. label .. modified .. ' %T'
  end
  return s .. '%#TabLineFill#'
end

vim.o.tabline = '%!v:lua.tabline()'
