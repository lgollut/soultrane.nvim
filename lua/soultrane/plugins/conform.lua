local no_lsp_on_save = { c = true, cpp = true, kotlin = true }

vim.api.nvim_create_user_command('FormatDisable', function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = 'Disable autoformat-on-save',
  bang = true,
})

vim.api.nvim_create_user_command('FormatEnable', function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = 'Re-enable autoformat-on-save',
})

return {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>cf',
      function()
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      desc = '[C]ode [F]ormat',
    },
  },
  opts = {
    notify_on_error = true,

    format_on_save = function(bufnr)
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end

      return {
        timeout_ms = 3000,
        lsp_format = no_lsp_on_save[vim.bo[bufnr].filetype] and 'never' or 'fallback',
      }
    end,

    formatters_by_ft = {
      lua = { 'stylua' },
      javascript = { 'prettierd' },
      typescript = { 'prettierd' },
      javascriptreact = { 'prettierd' },
      typescriptreact = { 'prettierd' },
      vue = { 'prettierd' },
      css = { 'prettierd' },
      html = { 'prettierd' },
      json = { 'prettierd' },
      jsonc = { 'prettierd' },
      yaml = { 'prettierd' },
      markdown = { 'prettierd' },
      php = { 'pint' },
      blade = { 'prettierd' },
      swift = { 'swiftformat' },
      taxi = { 'tks_lua_formatter' },
    },

    formatters = {
      prettierd = {
        env = {
          NO_COLOR = '1',
          FORCE_COLOR = '0',
          CLICOLOR = '0',
        },
      },
      tks_lua_formatter = {
        meta = {
          url = 'local formatter for .tks time tracking',
          description = 'Formats .tks logs with aligned project, time, and description columns',
        },
        format = function(_, _, lines, callback)
          callback(nil, require('soultrane.utils.tks_formatter').format_lines(lines))
        end,
      },
    },
  },
}
