local M = {}

function M.setup()
  vim.api.nvim_create_autocmd('BufReadCmd', {
    group = vim.api.nvim_create_augroup('kotlin-library-sources', { clear = true }),
    pattern = { 'jar://*', 'jrt://*' },
    desc = 'Load Kotlin LSP library sources',
    callback = function(event)
      local uri = vim.api.nvim_buf_get_name(event.buf)
      local clients = vim.lsp.get_clients { name = 'kotlin_lsp' }
      local client

      -- Prefer the project we navigated from when several Kotlin servers run.
      local previous = vim.fn.bufnr '#'
      for _, candidate in ipairs(clients) do
        if previous > 0 and vim.lsp.buf_is_attached(previous, candidate.id) then
          client = candidate
          break
        end
      end
      if not client and #clients == 1 then
        client = clients[1]
      end
      if not client then
        error 'No unambiguous Kotlin LSP client is available for this library'
      end

      -- Navigation ranges refer to this server-rendered source, not ZIP bytes.
      local response, request_error = client:request_sync('workspace/executeCommand', {
        command = 'decompile',
        arguments = { uri },
      }, 10000)
      local source = response and response.result
      if not source or type(source.code) ~= 'string' then
        error('Kotlin LSP could not load library source: ' .. vim.inspect(request_error or (response and response.err)))
      end

      local options = vim.bo[event.buf]
      options.modifiable = true
      vim.api.nvim_buf_set_lines(event.buf, 0, -1, false, vim.split(source.code:gsub('\r\n', '\n'), '\n', { plain = true }))
      options.buftype = 'nowrite'
      options.swapfile = false
      options.modified = false
      options.readonly = true
      options.modifiable = false
      options.filetype = type(source.language) == 'string' and source.language:lower() or 'kotlin'
      vim.lsp.buf_attach_client(event.buf, client.id)
    end,
  })
end

return M
