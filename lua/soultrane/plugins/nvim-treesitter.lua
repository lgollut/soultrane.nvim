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
        'json',
        'jsonc',
        'lua',
        'markdown',
        'php',
        'python',
        'query',
        'rust',
        'sql',
        'swift',
        'toml',
        'tsx',
        'twig',
        'typescript',
        'vim',
        'vue',
        'yaml',
        'zsh',
      },
    }
  end,
  config = function(_, opts)
    local treesitter = require 'nvim-treesitter'
    local using_new_api = type(treesitter.install) == 'function' and type(treesitter.get_installed) == 'function'

    if using_new_api then
      treesitter.setup { install_dir = opts.install_dir }
      treesitter.install(opts.languages)
    else
      treesitter.setup()
    end

    if not using_new_api then
      vim.opt.runtimepath:prepend(opts.install_dir)
      require('nvim-treesitter.configs').setup {
        parser_install_dir = opts.install_dir,
        sync_install = false,
        ensure_installed = opts.languages,
        auto_install = false,
        highlight = { enable = true },
        indent = { enable = true },
      }
    end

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
