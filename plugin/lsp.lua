vim.pack.add {
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/neovim/nvim-lspconfig',
}

require('mason').setup {}
vim.lsp.config('markdown_oxide', { filetypes = { 'markdown', 'vimwiki' } })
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
