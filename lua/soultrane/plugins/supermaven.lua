return {
  'supermaven-inc/supermaven-nvim',
  event = 'InsertEnter',
  config = function()
    require('supermaven-nvim').setup {
      -- keymaps = {
      --   accept_suggestion = '<C-y>',
      --   clear_suggestion = '<C-x>',
      --   accept_word = '<C-j>',
      -- },
      disable_inline_completion = false,
    }
  end,
}
