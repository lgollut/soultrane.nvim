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

      -- Disable "format_on_save lsp_fallback" for languages that don't
      -- have a well standardized coding style. You can add additional
      -- languages here or re-enable it for the disabled ones.
      local disable_filetypes = { c = true, cpp = true }
      local lsp_format_opt

      if disable_filetypes[vim.bo[bufnr].filetype] then
        lsp_format_opt = 'never'
      else
        lsp_format_opt = 'fallback'
      end

      return {
        timeout_ms = 3000,
        lsp_format = lsp_format_opt,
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
        command = 'lua',
        args = {
          '-e',
          string.format(
            'package.path = "%s/lua/?.lua;" .. package.path; local content = io.read("*all"); local formatter = require("soultrane.utils.tks_formatter"); print(formatter.format_tks(content))',
            vim.fn.stdpath 'config'
          ),
        },
        stdin = true,
      },
    },
  },
}
