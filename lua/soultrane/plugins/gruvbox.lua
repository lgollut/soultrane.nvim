local dark1Override = '#2E2E2E'

return {
  'ellisonleao/gruvbox.nvim',
  priority = 1000,
  config = function()
    local colors = require('gruvbox').palette

    require('gruvbox').setup {
      dim_inactive = false,
      transparent_mode = false,
      palette_overrides = {
        dark1 = dark1Override,
      },
      overrides = {
        SnacksPickerDir = { fg = colors.gray },
        SnacksPickerPathHidden = { fg = colors.light4 },
        SnacksPickerPathIgnored = { fg = colors.dark4 },
        SnacksPickerGitStatusUntracked = { fg = colors.neutral_purple },
      },
    }

    vim.cmd.colorscheme 'gruvbox'
    vim.cmd.hi 'Comment gui=italic'
  end,
  init = function()
    local colors = require('gruvbox').palette

    vim.api.nvim_create_autocmd('ColorScheme', {
      pattern = 'gruvbox',
      callback = function()
        vim.api.nvim_set_hl(0, 'StatusLine', { bg = colors.dark1 })
      end,
    })
  end,
}
