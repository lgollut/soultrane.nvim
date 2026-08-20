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

-- treesitter-based commentstring detection is not reliable for some templating
-- filetypes, so we provide explicit fallbacks here.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('set-commentstring', { clear = true }),
  pattern = { 'twig', 'blade', 'jsonc' },
  callback = function(args)
    local commentstrings = {
      twig = '{# %s #}',
      blade = '{{-- %s --}}',
      jsonc = '// %s',
    }

    vim.b.override_commentstring = commentstrings[args.match]
  end,
  desc = 'Set template commentstring fallbacks',
})
