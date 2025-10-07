return {
  'rachartier/tiny-inline-diagnostic.nvim',
  event = 'VeryLazy', -- Or `LspAttach`
  priority = 1000, -- needs to be loaded in first
  config = function()
    require('tiny-inline-diagnostic').setup {
      preset = 'classic',
      options = {
        show_source = {
          enabled = true,
          if_many = false,
        },
        use_icons_from_diagnostic = false,
        multilines = {
          enabled = true,
          always_show = false,
        },
      },
    }
  end,
}
