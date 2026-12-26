return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  build = ':TSUpdate',
  lazy = false,
  dependencies = {
    'nvim-treesitter/nvim-treesitter-context',
  },
  opts = function()
    return {
      install_dir = vim.fn.stdpath 'data' .. '/ts-parsers',
      languages = {
        'bash',
        'blade',
        'css',
        'diff',
        'dockerfile',
        'graphql',
        'html',
        'javascript',
        'json',
        'json5',
        'kotlin',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'php',
        'php_only',
        'python',
        'query',
        'regex',
        'rust',
        'sql',
        'swift',
        'toml',
        'tsx',
        'twig',
        'typescript',
        'vim',
        'vimdoc',
        'vue',
        'yaml',
      },
      filetypes = {
        'bash',
        'blade',
        'css',
        'diff',
        'dockerfile',
        'graphql',
        'html',
        'javascript',
        'javascriptreact',
        'json',
        'jsonc',
        'kotlin',
        'lua',
        'markdown',
        'php',
        'python',
        'query',
        'rust',
        'sh',
        'sql',
        'swift',
        'toml',
        'tsx',
        'twig',
        'typescript',
        'typescriptreact',
        'vim',
        'vue',
        'yaml',
        'yaml.docker-compose',
        'zsh',
      },
    }
  end,
  config = function(_, opts)
    local treesitter = require 'nvim-treesitter'
    treesitter.setup { install_dir = opts.install_dir }
    treesitter.install(opts.languages)

    vim.treesitter.language.register('bash', { 'zsh' })
    vim.treesitter.language.register('json5', { 'jsonc' })

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('soultrane-treesitter', { clear = true }),
      pattern = opts.filetypes,
      callback = function(args)
        pcall(vim.treesitter.start, args.buf)
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
      desc = 'Enable Treesitter highlighting and indentexpr',
    })
  end,
}
