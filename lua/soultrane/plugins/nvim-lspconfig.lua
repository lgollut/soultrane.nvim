return {
  'neovim/nvim-lspconfig',
  dependencies = {
    { 'williamboman/mason.nvim', config = true },
    'williamboman/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    { 'j-hui/fidget.nvim', opts = {} },
    'hrsh7th/cmp-nvim-lsp',
  },
  config = function()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end

        -- Jump to the definition of the word under your cursor.
        --  This is where a variable was first declared, or where a function is defined, etc.
        --  To jump back, press <C-t>.
        -- map('gd', function()
        --   Snacks.picker.lsp_definitions()
        -- end, '[G]oto [D]efinition')

        -- Find references for the word under your cursor.
        -- map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

        -- Jump to the implementation of the word under your cursor.
        --  Useful when your language has ways of declaring types without an actual implementation.
        -- map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

        -- map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

        -- Jump to the type of the word under your cursor.
        --  Useful when you're not sure what type a variable is and you want to see
        --  the definition of its *type*, not where it was *defined*.
        -- map('gt', require('telescope.builtin').lsp_type_definitions, '[C]ode Type [D]efinition')

        -- Fuzzy find all the symbols in your current document.
        --  Symbols are things like variables, functions, types, etc.
        -- map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')

        -- Fuzzy find all the symbols in your current workspace.
        --  Similar to document symbols, except searches over your entire project.
        -- map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

        -- Rename the variable under your cursor.
        --  Most Language Servers support renaming across files, etc.
        map('<leader>cr', vim.lsp.buf.rename, '[C]ode [R]ename')

        -- Execute a code action, usually your cursor needs to be on top of an error
        -- or a suggestion from your LSP for this to activate.
        map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
      end,
    })

    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())

    local vue_language_server_path = vim.fn.expand '$MASON/packages/vue-language-server/node_modules/@vue/language-server'

    local eslint_on_attach = vim.lsp.config.eslint.on_attach

    local servers = {
      html = {},
      cssls = {},
      css_variables = {},
      twiggy_language_server = {},
      vue_ls = {},
      intelephense = {
        init_options = {
          licenceKey = os.getenv 'INTELEPHENSE_KEY',
        },
        filetypes = { 'php', 'blade', 'php_only' },
        settings = {
          intelephense = {
            filetypes = { 'php', 'blade', 'php_only' },
            environment = {
              includePaths = { './vendor/laravel/framework/src/Illuminate', './.phpstorm.meta.php' },
            },
            files = {
              associations = { '*.php', '*.blade.php' }, -- Associating .blade.php files as well
              maxSize = 5000000,
            },
          },
        },
      },
      phpactor = {
        filetypes = { 'php', 'blade', 'php_only' },
      },
      eslint = {
        on_attach = function(client, bufnr)
          if not eslint_on_attach then
            return
          end

          eslint_on_attach(client, bufnr)

          vim.api.nvim_create_autocmd('BufWritePre', {
            buffer = bufnr,
            command = 'LspEslintFixAll',
          })
        end,
        settings = {
          codeActionOnSave = {
            enable = true,
          },
          flags = {
            unstable_config_lookup_from_file = true,
          },
        },
      },

      -- denols = {
      --   root_dir = utils.root_pattern('deno.json', 'deno.jsonc'),
      -- },

      ts_ls = {
        -- root_dir = utils.root_pattern('package.json', 'tsconfig.json', 'jsconfig.json'),
        single_file_support = true,
        init_options = {
          plugins = {
            {
              name = '@vue/typescript-plugin',
              location = vue_language_server_path,
              languages = { 'vue', 'javascript', 'typescript' },
            },
          },
        },

        filetypes = vim.list_extend({ 'vue' }, vim.lsp.config.ts_ls.filetypes),
      },

      lua_ls = {
        settings = {
          Lua = {
            completion = {
              callSnippet = 'Replace',
            },
          },
        },
      },

      bashls = {
        filetypes = { 'sh', 'zsh', 'bash' },
      },

      prismals = {
        filetypes = { 'prisma' },
      },
    }

    local other_tools = {
      'stylua',
      'cspell',
      'vue-language-server',
      'prettierd',
      'eslint_d',
      'twig-cs-fixer',
      'jsonlint',
      'markdownlint',
      'stylelint',
      'php-cs-fixer',
      'phpcbf',
      'phpstan',
      'phpcs',
      'pint',
      'blade-formatter',
      'shfmt',
    }

    require('mason-lspconfig').setup {
      ensure_installed = vim.tbl_keys(servers or {}),
      automatic_enable = vim.tbl_keys(servers or {}),
    }

    require('mason-tool-installer').setup { ensure_installed = other_tools }

    for server_name, config in pairs(servers) do
      vim.lsp.config(server_name, config)
    end
  end,
}
