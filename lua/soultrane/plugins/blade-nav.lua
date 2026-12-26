return {
  'ricardoramirezr/blade-nav.nvim',
  ft = { 'blade', 'php' }, -- optional, improves startup time
  init = function()
    vim.g.blade_nav = vim.tbl_deep_extend('force', vim.g.blade_nav or {}, {
      laravel_components = {
        'resources/views/common',
      },
    })
  end,
}
