local function save_snapshot()
  -- CodeSnap reads the marks set when leaving Visual mode.
  vim.cmd.normal { vim.keycode '<Esc>', bang = true }
  local base = vim.fn.expand '~/Desktop/CodeSnap-' .. os.date '%Y-%m-%d-%H%M%S'
  local path = base .. '.png'
  local index = 1
  while vim.uv.fs_lstat(path) do
    path = base .. '-' .. index .. '.png'
    index = index + 1
  end
  require('codesnap').save(path)
end

return {
  'mistricky/codesnap.nvim',
  keys = {
    { '<leader>cc', '<Esc><cmd>CodeSnap<cr>', mode = 'x', desc = 'Save selected code snapshot into clipboard' },
    { '<leader>cs', save_snapshot, mode = 'x', desc = 'Save selected code snapshot in ~/Desktop' },
    { '<leader>ci', '<Esc><cmd>CodeSnapASCII<cr>', mode = 'x', desc = 'Take a code snapshot in ASCII format' },
  },
  opts = {},
}
