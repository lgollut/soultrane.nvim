return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'master',
  build = ':TSUpdate',
  lazy = false,
  dependencies = {
    'nvim-treesitter/nvim-treesitter-context',
  },
  opts = function()
    local tree_sitter_cli_available = vim.fn.executable 'tree-sitter' == 1

    if tree_sitter_cli_available then
      local install = require 'nvim-treesitter.install'
      local ts_cli_version = vim.fn.systemlist({ 'tree-sitter', '--version' })[1] or ''
      local major, minor = ts_cli_version:match 'tree%-sitter (%d+)%.(%d+)'

      -- tree-sitter 0.25+ removed --no-bindings from `generate`.
      if tonumber(major) and tonumber(minor) and (tonumber(major) > 0 or tonumber(minor) >= 25) then
        install.ts_generate_args = { 'generate', '--abi', vim.treesitter.language_version }
      end
    end

    return {
      parser_install_dir = vim.fn.stdpath 'data' .. '/ts-parsers',
      sync_install = false,
      ensure_installed = {
        'bash',
        'blade',
        'css',
        'diff',
        'dockerfile',
        'graphql',
        'html',
        'javascript',
        'json',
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
      auto_install = tree_sitter_cli_available,
      highlight = {
        enable = true,
        additional_vim_regex_highlighting = { 'ruby' },
      },
      indent = { enable = true, disable = { 'ruby' } },
    }
  end,
  config = function(_, opts)
    vim.opt.runtimepath:prepend(opts.parser_install_dir)
    require('nvim-treesitter').setup()
    require('nvim-treesitter.configs').setup(opts)
    vim.treesitter.language.register('bash', { 'zsh' })
  end,
}
