-- taxi.vim registers an ungrouped Vimscript hook without an ID on every load.
-- Only clear it when no other ungrouped hook shares the exact pattern.
local filter = { event = 'BufWritePre', pattern = '*.tks' }
for _, hook in ipairs(vim.api.nvim_get_autocmds(filter)) do
  if not hook.group and hook.command ~= ':call TaxiFormatFile()' then
    return
  end
end
vim.api.nvim_clear_autocmds(filter)
