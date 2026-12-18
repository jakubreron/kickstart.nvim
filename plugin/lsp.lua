vim.pack.add {
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/neovim/nvim-lspconfig',
}

require('mason').setup {}
vim.lsp.config('markdown_oxide', { filetypes = { 'markdown', 'vimwiki' } })

-- Types for the vim.* API, only in the nvim config folder; replaces lazydev.nvim
vim.lsp.config('lua_ls', {
  on_init = function(client)
    if not vim.startswith(client.root_dir or '', vim.fn.stdpath 'config') then return end
    client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua or {}, {
      runtime = { version = 'LuaJIT' },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    })
  end,
  settings = { Lua = {} },
})
-- The Tailwind server knows @theme, @apply and @custom-variant; cssls only knows plain CSS and flags them.
vim.lsp.config('cssls', { settings = { css = { lint = { unknownAtRules = 'ignore' } } } })

require('mason-tool-installer').setup {
  ensure_installed = {
    'lua-language-server',
    'emmet-language-server',
    'bash-language-server',
    'tailwindcss-language-server',
    'stylelint-language-server',
    'json-lsp',
    'hyprls',
    'markdown-oxide',
    'html-lsp',
    'css-lsp',
    'eslint-lsp',
    'intelephense',
    'gopls',
    'sqls',
    'stylua',
    'biome',
    'markdownlint',
    'prettierd',
  },
}
-- TypeScript 7 has no tsserver.js, so ts_ls cannot use it; tsc serves LSP itself (`tsc --lsp --stdio`)
require('mason-lspconfig').setup { automatic_enable = { exclude = { 'ts_ls' } } }
vim.lsp.enable 'tsc'

-- LSP progress as native progress messages (from :help LspProgress), replaces fidget.nvim
vim.api.nvim_create_autocmd('LspProgress', {
  callback = function(ev)
    local value = ev.data.params.value
    vim.api.nvim_echo({ { value.message or 'done' } }, false, {
      id = 'lsp.' .. ev.data.params.token,
      kind = 'progress',
      source = 'vim.lsp',
      title = value.title,
      status = value.kind ~= 'end' and 'running' or 'success',
      percent = value.percentage,
    })
  end,
})
