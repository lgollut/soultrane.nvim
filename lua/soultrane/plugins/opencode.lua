return {
  'nickjvandyke/opencode.nvim',
  dependencies = { 'folke/snacks.nvim' },
  config = function()
    vim.opt.autoread = true

    vim.keymap.set('n', '<leader>o+', function()
      return require('opencode').operator() .. '_'
    end, { expr = true, desc = 'Mention line in OpenCode' })

    vim.keymap.set('x', '<leader>o+', function()
      return require('opencode').operator()
    end, { expr = true, desc = 'Mention selection in OpenCode' })

    vim.keymap.set('n', '<leader>ot', function()
      Snacks.terminal.toggle('opencode', { win = { position = 'right', enter = false } })
    end, { desc = 'Toggle OpenCode terminal' })
  end,
}
