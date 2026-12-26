local function wide(min_width)
  return function()
    return vim.o.columns > min_width
  end
end

local function branch_name(name)
  if vim.api.nvim_strwidth(name) < 15 then
    return name
  end
  return name:sub(1, 15):gsub('[-_]$', '') .. '..'
end

local function search_count(count)
  if count == '' or count == '[0/0]' then
    return ''
  end
  return 'SEARCH: ' .. vim.fn.getreg '/' .. ' ' .. count
end

local noice_command = {
  function()
    return require('noice').api.status.command.get()
  end,
  cond = function()
    return package.loaded.noice and require('noice').api.status.command.has()
  end,
}

return {
  'nvim-lualine/lualine.nvim',
  dependencies = { 'ellisonleao/gruvbox.nvim', 'nvim-tree/nvim-web-devicons', 'nickjvandyke/opencode.nvim' },
  opts = function()
    local colors = require('gruvbox').palette
    -- Keep Gruvbox's original dark1 for these sections, even with the StatusLine override.
    local git_color = { fg = colors.light0, bg = '#3c3836' }

    return {
      options = {
        component_separators = '',
        section_separators = '',
        theme = {
          normal = { a = { bg = colors.dark_aqua }, c = { bg = 'StatusLine' } },
          insert = { a = { bg = colors.neutral_blue } },
          visual = { a = { bg = colors.neutral_purple } },
          replace = { a = { bg = colors.neutral_orange } },
        },
      },
      sections = {
        lualine_a = { 'mode' },
        lualine_b = {},
        lualine_c = {
          {
            function()
              return vim.fn.fnamemodify(vim.fn.getcwd(), ':t')
            end,
            color = git_color,
          },
          { 'branch', icon = '', color = git_color, fmt = branch_name },
          {
            'filename',
            path = 4,
            shorting_target = vim.fn.winwidth(0) / 2,
            symbols = { modified = '●' },
            cond = function()
              return vim.fn.expand '%:t' ~= ''
            end,
          },
          '%=',
          noice_command,
        },
        lualine_x = { 'selectioncount', { 'searchcount', fmt = search_count } },
        lualine_y = {
          { 'filetype', cond = wide(100) },
          {
            'diagnostics',
            sources = { 'nvim_diagnostic' },
            symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' },
            cond = wide(100),
          },
          { 'diff', cond = wide(120) },
        },
        lualine_z = { 'location', 'progress', { require('opencode').statusline } },
      },
      inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {},
        lualine_x = {},
        lualine_y = {},
        lualine_z = {},
      },
    }
  end,
}
