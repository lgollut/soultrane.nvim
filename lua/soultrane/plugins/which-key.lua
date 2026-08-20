return {
  'folke/which-key.nvim',
  event = 'VimEnter',
  opts = {
    preset = 'modern',
    icons = {
      mappings = vim.g.have_nerd_font,
      keys = vim.g.have_nerd_font and {},
    },

    spec = {
      -- { '<leader>a', group = '[A]gent', mode = { 'n', 'x' } },
      { '<leader>c', group = '[C]ode', mode = { 'n', 'x' } },
      { '<leader>f', group = '[F]iles' },
      { '<leader>g', group = '[G]it stuff' },
      { '<leader>h', group = '[H]unk' },
      { '<leader>m', group = '[M]arkdown' },
      { '<leader>o', group = '[O]pencode' },
      { '<leader>s', group = '[S]earch' },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>u', group = '[U]I' },
      { '<leader>w', group = '[W]orkspace' },
      { '<leader>y', group = '[Y]ank' },
      { 'g', group = '[G]oto' },
    },
  },
  keys = {
    {
      '<leader>?',
      function()
        require('which-key').show { global = false }
      end,
      desc = 'Buffer Local Keymaps (which-key)',
    },
  },
}
