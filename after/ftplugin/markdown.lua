-- o, O and Enter continue a list item (with its empty checkbox); the stock ftplugin only keeps the indent, so this runs after it
vim.bo.comments = 'b:* [ ],b:- [ ],b:*,b:-,b:+,n:>'
vim.opt_local.formatoptions:append 'ro'
