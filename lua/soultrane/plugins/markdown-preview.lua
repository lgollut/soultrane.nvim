return {
  'selimacerbas/markdown-preview.nvim',
  dependencies = { 'selimacerbas/live-server.nvim' },
  cmd = {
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
    require('markdown_preview').setup {
      instance_mode = 'takeover',
      open_browser = true,
      debounce_ms = 300,
    }

    vim.keymap.set('n', '<leader>mps', '<cmd>MarkdownPreview<cr>', { desc = 'Markdown Preview Start' })
    vim.keymap.set('n', '<leader>mpS', '<cmd>MarkdownPreviewStop<cr>', { desc = 'Markdown Preview Stop' })
    vim.keymap.set('n', '<leader>mpr', '<cmd>MarkdownPreviewRefresh<cr>', { desc = 'Markdown Preview Refresh' })
  end,
}
