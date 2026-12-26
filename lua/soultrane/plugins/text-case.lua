return {
  'johmsalas/text-case.nvim',
  dependencies = { 'nvim-telescope/telescope.nvim' },
  config = function()
    require('textcase').setup {}
    require('telescope').load_extension 'textcase'

    -- Common function to set up mappings for each case
    local function setup_textcase_keymaps(key, case, desc, op_desc, rename_key)
      -- Normal mode: Convert current word
      vim.keymap.set('n', 'ga' .. key, function()
        require('textcase').current_word(case)
      end, { noremap = true, silent = true, desc = 'Convert to ' .. desc })
      -- Normal mode: LSP rename
      vim.keymap.set('n', 'ga' .. (rename_key or key:upper()), function()
        require('textcase').lsp_rename(case)
      end, { noremap = true, silent = true, desc = 'LSP rename to ' .. desc })
      -- Normal mode: Operator
      vim.keymap.set('n', 'gao' .. key, function()
        require('textcase').operator(case)
      end, { noremap = true, silent = true, desc = op_desc })
      -- Visual mode: Operator
      vim.keymap.set('x', 'ga' .. key, function()
        require('textcase').operator(case)
      end, { noremap = true, silent = true, desc = 'Convert to ' .. desc })
    end

    -- Define key mappings for various cases
    setup_textcase_keymaps('k', 'to_dash_case', 'kebab-case', 'to-kebab-case')
    setup_textcase_keymaps('d', 'to_dot_case', 'dot.case', 'to.dot.case')
    setup_textcase_keymaps('t', 'to_title_case', 'Title Case', 'To Title Case')
    setup_textcase_keymaps('/', 'to_path_case', 'path/case', 'to/path/case', '?')
    setup_textcase_keymaps('<space>', 'to_phrase_case', 'phrase case', 'to phrase case', '_')
  end,
}
