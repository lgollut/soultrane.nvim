local format = dofile('lua/soultrane/utils/tks_formatter.lua').format_lines

local function check(input, expected)
  local actual = format(input)
  assert(vim.deep_equal(actual, expected), vim.inspect(actual) .. ' differs from ' .. vim.inspect(expected))
  assert(vim.deep_equal(format(actual), actual), 'Formatting twice changed the output')
end

check({}, {})
check({ 'before 1 keep me', '1/1/26', '2/1/26' }, { 'before 1 keep me', '', '1/1/26', '', '2/1/26', '' })
check({ '# header', '# more', 'a 1 note', '# pause', 'b 2 more', 'unparsed' }, { '# header', '# more', 'a 1 note', '', '# pause', 'b 2 more', 'unparsed', '' })
check({ '1/1/26', '# only a comment', '2/1/26', 'x 1 hi', '# footer' }, { '1/1/26', '', '# only a comment', '', '2/1/26', '', 'x 1 hi', '', '# footer' })
check({ '1/1/26', 'A 1 x', '= b 2.5 y', '?c 22.25 z', '2/1/26', 'd 3 hi' }, {
  '1/1/26',
  '',
  'A    1    x',
  '= b  2.5  y',
  '? c 22.25 z',
  '',
  '2/1/26',
  '',
  'd 3 hi',
  '',
})

-- Reproduce taxi.vim's Vimscript hooks without running the Taxi CLI.
vim.cmd [[
  autocmd BufWritePre *.tks :call TaxiFormatFile()
  autocmd BufWritePost *.tks :call s:taxi_balance()
  autocmd BufRead *.tks :call TaxiAssmbleAliases()
]]
local group = vim.api.nvim_create_augroup('test-tks', {})
vim.api.nvim_create_autocmd('BufWritePre', { group = group, pattern = '*.tks', command = 'echo "unrelated"' })
dofile 'after/ftplugin/taxi.lua'
local function hooks(event)
  return vim.api.nvim_get_autocmds { event = event, pattern = '*.tks' }
end
assert(#hooks 'BufWritePre' == 1 and hooks('BufWritePre')[1].group == group)
assert(#hooks 'BufWritePost' == 1 and #hooks 'BufRead' == 1)
