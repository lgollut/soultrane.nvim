return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local lint = require 'lint'

    -- ESLint runs through the language server.
    lint.linters_by_ft = {
      css = { 'stylelint' },
      dockerfile = { 'hadolint' },
      html = { 'htmlhint' },
      json = { 'jsonlint' },
      markdown = { 'markdownlint' },
      python = { 'pylint' },
      php = { 'phpstan' },
      swift = { 'swiftlint' },
    }

    local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
      group = lint_augroup,
      callback = function()
        lint.try_lint()
      end,
    })

    vim.keymap.set('n', '<leader>cl', function()
      lint.try_lint()
    end, { desc = '[C]ode [L]int' })
  end,
}
