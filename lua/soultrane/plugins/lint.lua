return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local lint = require 'lint'

    lint.linters_by_ft = lint.linters_by_ft or {}

    lint.linters_by_ft['css'] = { 'stylelint' }
    lint.linters_by_ft['dockerfile'] = { 'hadolint' }
    lint.linters_by_ft['html'] = { 'htmlhint' }
    lint.linters_by_ft['json'] = { 'jsonlint' }
    lint.linters_by_ft['markdown'] = { 'markdownlint' }
    lint.linters_by_ft['python'] = { 'pylint' }
    lint.linters_by_ft['php'] = { 'phpstan' }
    lint.linters_by_ft['swift'] = { 'swiftlint' }

    -- Eslint is run through the lsp integration
    lint.linters_by_ft['javascript'] = nil
    lint.linters_by_ft['javascriptreact'] = nil
    lint.linters_by_ft['typescript'] = nil
    lint.linters_by_ft['typescriptreact'] = nil

    lint.linters_by_ft['clojure'] = nil
    lint.linters_by_ft['inko'] = nil
    lint.linters_by_ft['janet'] = nil
    lint.linters_by_ft['rst'] = nil
    lint.linters_by_ft['ruby'] = nil
    lint.linters_by_ft['terraform'] = nil
    lint.linters_by_ft['text'] = nil

    -- Create autocommand which carries out the actual linting
    -- on the specified events.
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
