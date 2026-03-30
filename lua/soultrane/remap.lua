vim.keymap.set('i', 'jk', '<esc>', { desc = 'Exit insert mode' })
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', 'Y', 'y$')
vim.keymap.set({ 'n', 'v' }, '<leader>y', '"+y', { desc = 'Yank to system clipboard' })
vim.keymap.set('n', '<leader>Y', '"+y$', { desc = 'Yank till end of line to system clipboard' })

vim.keymap.set({ 'n', 'v' }, '<leader>d', '"+d', { desc = 'Cut to system clipboard' })
vim.keymap.set('n', '<leader>D', '"+D', { desc = 'Cut till end of line to system clipboard' })

vim.keymap.set('x', '<leader>p', '"_dP', { desc = 'Paste without overwriting register' })

vim.keymap.set('n', '<C-d>', '<C-d>zz')
vim.keymap.set('n', '<C-u>', '<C-u>zz')
vim.keymap.set('n', 'n', 'nzzzv')
vim.keymap.set('n', 'N', 'Nzzzv')

vim.keymap.set('n', '<leader>m', "<cmd>lua require('notify').dismiss({ silent = true, pending = true })<CR>", { desc = 'Dismiss notifications' })

vim.keymap.set('n', '<leader>cq', function()
  vim.fn.setqflist {}
end, { desc = 'Clear quickfix list' })

local function yank_diagnostic(register)
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diags = vim.diagnostic.get(0, { lnum = row })
  if not diags or vim.tbl_isempty(diags) then
    print 'No diagnostic on current line'
    return
  end
  local messages = {}
  for _, d in ipairs(diags) do
    table.insert(messages, d.message)
  end
  local diag_text = table.concat(messages, '\n')
  vim.fn.setreg(register, diag_text)
  print('Diagnostic yanked to ' .. (register == '+' and 'clipboard' or 'unnamed register') .. '!')
end

local function yank_relative_filepath()
  local filepath = vim.fn.expand '%:.'
  vim.fn.setreg('+', filepath)
  print 'Relative filepath yanked to clipboard!'
end

vim.keymap.set('n', '<leader>yD', function()
  yank_diagnostic '+'
end, { desc = '[Y]ank Diagnostics to Clipboard' })

vim.keymap.set('n', '<leader>yd', function()
  yank_diagnostic '"'
end, { desc = '[Y]ank Diagnostics to Unnamed register' })

vim.keymap.set('n', '<leader>fy', yank_relative_filepath, { desc = '[Y]ank Relative Filepath to Clipboard' })
