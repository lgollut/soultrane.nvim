vim.filetype.add {
  filename = {
    ['docker-compose.yml'] = 'yaml.docker-compose',
    ['docker-compose.yaml'] = 'yaml.docker-compose',
    ['compose.yml'] = 'yaml.docker-compose',
    ['compose.yaml'] = 'yaml.docker-compose',
  },
  pattern = {
    ['.*%.blade%.php'] = 'blade',
  },
}

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- treesitter with twig files seems to set the commentstring option
-- as if in an html document so we override that here
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('set-commentstring', { clear = true }),
  pattern = { 'twig' },
  callback = function()
    vim.b.override_commentstring = '{# %s #}'
  end,
  desc = 'Change commentstring for twig files',
})
