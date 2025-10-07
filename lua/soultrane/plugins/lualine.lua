local colors = require('gruvbox').palette

local conditions = {
  buffer_not_empty = function()
    return vim.fn.empty(vim.fn.expand '%:t') ~= 1
  end,
  buffer_empty = function()
    return vim.fn.empty(vim.fn.expand '%:t') == 1
  end,
  screen_width = function(min_w)
    return function()
      return vim.o.columns > min_w
    end
  end,
  check_git_workspace = function()
    local filepath = vim.fn.expand '%:p:h'
    local gitdir = vim.fn.finddir('.git', filepath .. ';')
    return gitdir and #gitdir > 0 and #gitdir < #filepath
  end,
  diff_mode = function()
    return vim.o.diff == true
  end,
}

local function truncate_string(s, opts)
  opts = vim.tbl_extend('force', {
    should_truncate = true,
    maxlen = 0,
  }, opts or {})
  if opts.should_truncate and opts.maxlen == 0 then
    return ''
  end
  if opts.should_truncate and vim.api.nvim_strwidth(s) >= opts.maxlen then
    local trimmed = string.sub(s, 1, opts.maxlen)
    local pattern = '[-_]$'
    s = string.gsub(trimmed, pattern, '') .. '..'
  end
  return s
end

local theme = {
  normal = { a = { bg = colors.dark_aqua }, c = { bg = 'StatusLine' } },
  insert = { a = { bg = colors.neutral_blue } },
  visual = { a = { bg = colors.neutral_purple } },
  replace = { a = { bg = colors.neutral_orange } },
}

local mode = {
  'mode',
}

local branch = {
  'branch',
  icon = '',
  color = { fg = colors.light0, bg = colors.dark1 },
  fmt = function(s)
    if #s == 0 then
      return ''
    end

    -- PERF: is it ok to run this on each render
    local h = vim.api.nvim_get_hl(0, {
      name = 'StatusLine',
    })

    vim.api.nvim_set_hl(0, 'LualineBranch', {
      bg = colors.bright_orange,
      fg = h.fg,
    })

    s = truncate_string(s, {
      maxlen = 15,
      -- should_truncate = vim.o.columns < 150,
    })
    return s
  end,
}

local diff = {
  'diff',
  -- symbols = { added = " ", modified = " ", removed = " " },
  -- colored = false,
  cond = conditions.screen_width(120),
}

local diagnostics = {
  'diagnostics',
  sources = { 'nvim_diagnostic' },
  symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' },
  -- colored = false,
  -- symbols = { error = "E:", warn = "W:", info = "I:", hint = "H:" },
  cond = conditions.screen_width(100),
}

local no_file = {
  function()
    -- PERF: is it ok to run this on each render
    local h = vim.api.nvim_get_hl(0, {
      name = 'StatusLine',
    })
    vim.api.nvim_set_hl(0, 'LualineNoFile', {
      bold = true,
      bg = h.bg,
      fg = h.fg,
    })
    local s = ' neovim'
    return '%#LualineNoFile#' .. s
  end,
  cond = conditions.buffer_empty,
}

local filename = {
  'filename',
  path = 4,
  shorting_target = vim.fn.winwidth(0) / 2,
  symbols = {
    modified = '●',
  },
  cond = conditions.buffer_not_empty,
}

local cwd = {
  color = { fg = colors.light0, bg = colors.dark1 },
  function()
    return vim.fn.fnamemodify(vim.fn.getcwd(), ':t')
  end,
}

local separator = {
  '%=',
}

local space = {
  function()
    return ' '
  end,
}

local macro = {
  function()
    local char_register = vim.fn.reg_recording()
    if #char_register > 0 then
      return '[REC @' .. char_register .. ']'
    end
    return ''
  end,
  -- color = 'Visual',
}

local searchcount = {
  'searchcount',
  -- color = 'Search',
  fmt = function(s)
    if s == '' or s == '[0/0]' then
      return ''
    end
    local search_pattern = vim.fn.getreg '/'
    return 'SEARCH: ' .. search_pattern .. ' ' .. s
  end,
}

local selectioncount = {
  'selectioncount',
  -- color = 'Visual',
}

local location = {
  'location',
}

local max_line = {
  function()
    return vim.fn.line '$'
  end,
  cond = conditions.buffer_not_empty,
}

local encoding = {
  'encoding',
}

local filetype = {
  -- "%y",
  'filetype',
  cond = conditions.screen_width(100),
  -- colored = false,
}

local filetype_icon = {
  'filetype',
  icon_only = true,
}

local progress = {
  'progress',
}

local noicecmd = {
  function()
    return require('noice').api.status.command.get()
  end,
  cond = function()
    return package.loaded['noice'] and require('noice').api.status.command.has()
  end,
  -- color = function()
  --   return LazyVim.ui.fg 'Statement'
  -- end,
}

return {
  'nvim-lualine/lualine.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  opts = {
    options = {
      -- Disable sections and component separators
      component_separators = '',
      section_separators = '',
      theme = theme,
      disabled_filetypes = {
        statusline = { 'Avante', 'AvanteSelectedFiles' },
      },
    },
    sections = {
      -- these are to remove the defaults
      lualine_a = { mode },
      lualine_b = {},
      lualine_c = {
        -- filetype_icon,
        cwd,
        branch,
        filename,
        separator,
        noicecmd,
        -- '%f',
        -- '%m',
      },
      lualine_x = {
        -- noicecmd,
        selectioncount,
        searchcount,
        -- macro,
      },
      lualine_y = {
        filetype,
        diagnostics,
        diff,
      },
      lualine_z = {
        location,
        progress,
      },
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    },
  },
}
