local eslint_on_attach = vim.lsp.config.eslint.on_attach
local eslint_before_init = vim.lsp.config.eslint.before_init
local eslint_fix_group = vim.api.nvim_create_augroup('lsp-eslint-fix', { clear = false })

local function find_file(root, names)
  if type(root) ~= 'string' or root == '' then
    return nil
  end
  return vim.fs.find(names, { path = root, upward = true, type = 'file', follow = true })[1]
end

local function read_json_file(path)
  if not path then
    return nil
  end
  local ok, data = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(path), '\n'))
  end)
  if ok and type(data) == 'table' then
    return data
  end
end

-- Prefer the installed version over the range declared in package.json.
local function eslint_version(root, manifest)
  local installed = read_json_file(find_file(root, 'node_modules/eslint/package.json'))
  local function parse(version)
    if type(version) == 'string' then
      local major, minor = version:match '(%d+)%.(%d+)'
      if major then
        return { major = tonumber(major), minor = tonumber(minor) }
      end
    end
  end

  return parse(installed and installed.version)
    or parse((manifest.devDependencies or {}).eslint or (manifest.dependencies or {}).eslint or (manifest.peerDependencies or {}).eslint)
end

local function use_flat_config(root, manifest)
  if find_file(root, { 'eslint.config.js', 'eslint.config.mjs', 'eslint.config.cjs', 'eslint.config.ts', 'eslint.config.mts', 'eslint.config.cts' }) then
    return true
  end
  if manifest.eslintConfig ~= nil or find_file(root, { '.eslintrc', '.eslintrc.js', '.eslintrc.cjs', '.eslintrc.yaml', '.eslintrc.yml', '.eslintrc.json' }) then
    return false
  end
  -- Leave the server default untouched when there is no explicit config.
  return nil
end

return {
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

    local manifest = read_json_file(find_file(config.root_dir, 'package.json')) or {}
    local version = eslint_version(config.root_dir, manifest)
    local flat = use_flat_config(config.root_dir, manifest)

    config.settings = config.settings or {}
    config.settings.options = config.settings.options or {}
    config.settings.experimental = config.settings.experimental or {}

    if flat ~= nil then
      config.settings.experimental.useFlatConfig = flat
      config.settings.useFlatConfig = flat
    end

    if version and version.major == 9 and version.minor >= 30 then
      config.settings.options.flags = { 'v10_config_lookup_from_file' }
    elseif version and version.major == 9 and version.minor >= 12 then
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
}
