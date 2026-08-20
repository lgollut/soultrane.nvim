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
    local vue_ts_plugin = nil

    if vim.uv.fs_stat(vue_language_server_path) then
      vue_ts_plugin = {
        name = '@vue/typescript-plugin',
        location = vue_language_server_path,
        languages = { 'vue', 'javascript', 'typescript' },
      }
    end

    local eslint_on_attach = vim.lsp.config.eslint.on_attach
    local eslint_before_init = vim.lsp.config.eslint.before_init
    local eslint_fix_group = vim.api.nvim_create_augroup('lsp-eslint-fix', { clear = false })

    local function find_file_upwards(start_dir, relative_path)
      if type(start_dir) ~= 'string' or start_dir == '' then
        return nil
      end

      local current_dir = start_dir

      while current_dir and current_dir ~= '' do
        local file_path = current_dir .. '/' .. relative_path
        if vim.uv.fs_stat(file_path) then
          return file_path
        end

        local parent_dir = vim.fs.dirname(current_dir)
        if parent_dir == current_dir then
          break
        end

        current_dir = parent_dir
      end

      return nil
    end

    local function read_json_file(file_path)
      if type(file_path) ~= 'string' or file_path == '' then
        return nil
      end

      local ok_read, lines = pcall(vim.fn.readfile, file_path)
      if not ok_read or not lines then
        return nil
      end

      local ok_decode, json = pcall(vim.json.decode, table.concat(lines, '\n'))
      if not ok_decode or type(json) ~= 'table' then
        return nil
      end

      return json
    end

    local function extract_version(version)
      if type(version) ~= 'string' then
        return nil
      end

      local major, minor, patch = version:match '(%d+)%.(%d+)%.?(%d*)'
      if not major or not minor then
        return nil
      end

      return {
        major = tonumber(major),
        minor = tonumber(minor),
        patch = tonumber(patch) or 0,
      }
    end

    local function get_eslint_version(root_dir)
      local eslint_package_json_path = find_file_upwards(root_dir, 'node_modules/eslint/package.json')
      local eslint_package_json = read_json_file(eslint_package_json_path)
      if eslint_package_json then
        local installed_version = extract_version(eslint_package_json.version)
        if installed_version then
          return installed_version
        end
      end

      local workspace_package_json_path = find_file_upwards(root_dir, 'package.json')
      local workspace_package_json = read_json_file(workspace_package_json_path)
      if not workspace_package_json then
        return nil
      end

      local declared_version = (workspace_package_json.devDependencies or {}).eslint
        or (workspace_package_json.dependencies or {}).eslint
        or (workspace_package_json.peerDependencies or {}).eslint

      return extract_version(declared_version)
    end

    local function detect_flat_config_usage(root_dir)
      if type(root_dir) ~= 'string' or root_dir == '' then
        return nil
      end

      local flat_config_file = vim.fs.find({
        'eslint.config.js',
        'eslint.config.mjs',
        'eslint.config.cjs',
        'eslint.config.ts',
        'eslint.config.mts',
        'eslint.config.cts',
      }, {
        path = root_dir,
        upward = true,
        type = 'file',
        limit = 1,
      })[1]

      if flat_config_file then
        return true
      end

      local legacy_config_file = vim.fs.find({
        '.eslintrc',
        '.eslintrc.js',
        '.eslintrc.cjs',
        '.eslintrc.yaml',
        '.eslintrc.yml',
        '.eslintrc.json',
      }, {
        path = root_dir,
        upward = true,
        type = 'file',
        limit = 1,
      })[1]

      if legacy_config_file then
        return false
      end

      local package_json_path = find_file_upwards(root_dir, 'package.json')
      if not package_json_path then
        return nil
      end

      local package_json = read_json_file(package_json_path)
      if type(package_json) == 'table' and package_json.eslintConfig ~= nil then
        return false
      end

      return nil
    end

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

      eslint = {
        on_attach = function(client, bufnr)
          if not eslint_on_attach then
            return
          end

          eslint_on_attach(client, bufnr)

          -- Keep formatting responsibility in conform/prettierd.
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false

          if not vim.b[bufnr].eslint_fix_on_save then
            vim.b[bufnr].eslint_fix_on_save = true

            vim.api.nvim_create_autocmd('BufWritePre', {
              group = eslint_fix_group,
              buffer = bufnr,
              callback = function()
                if vim.fn.exists ':LspEslintFixAll' > 0 then
                  vim.cmd 'silent! LspEslintFixAll'
                elseif vim.fn.exists ':EslintFixAll' > 0 then
                  vim.cmd 'silent! EslintFixAll'
                else
                  vim.lsp.buf.code_action {
                    context = { only = { 'source.fixAll.eslint' }, diagnostics = {} },
                    apply = true,
                  }
                end
              end,
              desc = 'Apply eslint fixes on save',
            })
          end
        end,
        before_init = function(params, config)
          if eslint_before_init then
            eslint_before_init(params, config)
          end

          local eslint_version = get_eslint_version(config.root_dir)
          local use_flat_config = detect_flat_config_usage(config.root_dir)

          config.settings = config.settings or {}
          config.settings.options = config.settings.options or {}
          config.settings.experimental = config.settings.experimental or {}

          if use_flat_config ~= nil then
            config.settings.experimental.useFlatConfig = use_flat_config
            config.settings.useFlatConfig = use_flat_config
          end

          if eslint_version and eslint_version.major == 9 and eslint_version.minor >= 30 then
            config.settings.options.flags = { 'v10_config_lookup_from_file' }
          elseif eslint_version and eslint_version.major == 9 and eslint_version.minor >= 12 then
            config.settings.options.flags = { 'unstable_config_lookup_from_file' }
          else
            config.settings.options.flags = nil
          end
        end,
        settings = {
          codeActionOnSave = {
            enable = true,
            mode = 'all',
          },
          experimental = {
            useFlatConfig = false,
          },
        },
      },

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
      ensure_installed = vim.tbl_keys(servers or {}),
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
