return {
  'ricardoramirezr/blade-nav.nvim',
  ft = { 'blade', 'php' }, -- optional, improves startup time
  init = function()
    local nvim = rawget(_G, 'vim')

    if not nvim then
      return
    end

    nvim.g.blade_nav = nvim.tbl_deep_extend('force', nvim.g.blade_nav or {}, {
      laravel_components = {
        'resources/views/common',
      },
    })
  end,
}
