return {
  'mistricky/codesnap.nvim',
  build = 'make',
  keys = {
    { '<leader>cc', '<Esc><cmd>CodeSnap<cr>', mode = 'x', desc = 'Save selected code snapshot into clipboard' },
    { '<leader>cs', '<Esc><cmd>CodeSnapSave<cr>', mode = 'x', desc = 'Save selected code snapshot in ~/Desktop' },
    { '<leader>ci', '<Esc><cmd>CodeSnapASCII<cr>', mode = 'x', desc = 'Take a code snapshot in ASCII format' },
  },
  opts = {
    save_path = '~/Desktop',
    has_breadcrumbs = false,
    bg_theme = 'bamboo',
    bg_x_padding = 32,
    bg_y_padding = 24,
    bg_padding = nil,
    watermark = '',
    mac_window_bar = false,
  },
}
