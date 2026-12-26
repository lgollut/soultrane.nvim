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
    require('soultrane.utils.kotlin').setup()

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end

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
    local vue_ts_plugin

    if vim.uv.fs_stat(vue_language_server_path) then
      vue_ts_plugin = {
        name = '@vue/typescript-plugin',
        location = vue_language_server_path,
        languages = { 'vue', 'javascript', 'typescript' },
      }
    end

    local servers = {
      html = {},
      cssls = {},
      css_variables = {},
      twiggy_language_server = { workspace_required = true },
      vue_ls = {},
      kotlin_lsp = {},
      intelephense = {
        init_options = {
          licenceKey = os.getenv 'INTELEPHENSE_KEY',
        },
        filetypes = { 'php', 'blade' },
        settings = {
          intelephense = {
            filetypes = { 'php', 'blade' },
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

      eslint = require 'soultrane.utils.eslint',

      ts_ls = {
        single_file_support = true,
        init_options = {
          plugins = vue_ts_plugin and { vue_ts_plugin } or {},
        },

        filetypes = vim.list_extend({ 'vue' }, vim.deepcopy(vim.lsp.config.ts_ls.filetypes or {})),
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

      dockerls = {},
      docker_compose_language_service = {},
    }

    local other_tools = {
      'blade-formatter',
      'cspell',
      'eslint_d',
      'hadolint',
      'jsonlint',
      'htmlhint',
      'markdownlint',
      'php-cs-fixer',
      'phpcbf',
      'phpcs',
      'phpstan',
      'pint',
      'pylint',
      'prettierd',
      'shfmt',
      'stylelint',
      'stylua',
      'swiftformat',
      'swiftlint',
      'twig-cs-fixer',
    }

    require('mason-lspconfig').setup {
      ensure_installed = vim.tbl_keys(servers),
    }

    require('mason-tool-installer').setup { ensure_installed = other_tools }

    for server_name, config in pairs(servers) do
      config.capabilities = vim.tbl_deep_extend('force', {}, capabilities, config.capabilities or {})
      vim.lsp.config(server_name, config)
      vim.lsp.enable(server_name)
    end

    -- sourcekit-lsp is installed outside Mason on macOS. For Xcode projects,
    -- prefer the Xcode-provided binary while keeping upstream root detection
    -- from nvim-lspconfig for buildServer.json/xcodeproj/xcworkspace support.
    vim.lsp.config('sourcekit', {
      capabilities = vim.tbl_deep_extend('force', {}, capabilities),
      cmd = { 'xcrun', 'sourcekit-lsp' },
      single_file_support = false,
    })
    vim.lsp.enable 'sourcekit'
  end,
}
