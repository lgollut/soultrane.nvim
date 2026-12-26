return {
  'selimacerbas/mdkite.nvim',
  dependencies = { 'selimacerbas/kitehost.nvim' },
  cmd = {
    'MdKite',
    'MarkdownPreview',
    'MarkdownPreviewRefresh',
    'MarkdownPreviewStop',
  },
  ft = {
    'markdown',
    'mdx',
    'mermaid',
  },
  config = function()
    require('mdkite').setup {
      instance_mode = 'takeover',
      open_browser = true,
      debounce_ms = 300,
    }

    vim.keymap.set('n', '<leader>mps', '<cmd>MdKite start<cr>', { desc = 'Markdown Preview Start' })
    vim.keymap.set('n', '<leader>mpS', '<cmd>MdKite stop<cr>', { desc = 'Markdown Preview Stop' })
    vim.keymap.set('n', '<leader>mpr', '<cmd>MdKite refresh<cr>', { desc = 'Markdown Preview Refresh' })
  end,
}
