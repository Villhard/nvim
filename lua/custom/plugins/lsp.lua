local project_ruff = require 'custom.project_ruff'

vim.pack.add { 'https://github.com/j-hui/fidget.nvim' }
require('fidget').setup {}

-- Built-in nvim 0.11+ gr* mappings make `gr` wait for timeoutlen; the IDE scheme uses gd/gy/gr/gi/gh instead.
-- Built-in gO (document outline) is replaced by <leader>so.
for _, key in ipairs { 'grn', 'grr', 'gri', 'grt', 'grx', 'gra', 'gO' } do
  pcall(vim.keymap.del, 'n', key)
end
pcall(vim.keymap.del, 'x', 'gra')

local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = true })
local detach_augroup = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true })

local function has_document_highlight_client(buf, exclude_client_id)
  for _, c in ipairs(vim.lsp.get_clients { bufnr = buf }) do
    if c.id ~= exclude_client_id and c:supports_method('textDocument/documentHighlight', buf) then return true end
  end
  return false
end

vim.api.nvim_create_autocmd('LspDetach', {
  group = detach_augroup,
  callback = function(event)
    if has_document_highlight_client(event.buf, event.data.client_id) then return end
    if vim.api.nvim_buf_is_valid(event.buf) then vim.lsp.util.buf_clear_references(event.buf) end
    vim.api.nvim_clear_autocmds { group = highlight_augroup, buffer = event.buf }
  end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('<leader>cr', vim.lsp.buf.rename, 'Rename')

    map('<leader>ca', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      if #vim.api.nvim_get_autocmds { group = highlight_augroup, buffer = event.buf } == 0 then
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = function(ev) vim.lsp.util.buf_clear_references(ev.buf) end,
        })
      end
    end

    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      map('<leader>uh', function()
        local filter = { bufnr = event.buf }
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
      end, 'Toggle inlay hints')
    end
  end,
})

---@type table<string, vim.lsp.Config>
local servers = {
  ty = {},
  ruff = {
    -- Neovim otherwise starts the server in its own cwd, even when the file belongs to another project.
    cmd = function(dispatchers, config) return vim.lsp.rpc.start({ project_ruff, 'server' }, dispatchers, config.root_dir and { cwd = config.root_dir } or nil) end,
    root_dir = function(buf, on_dir)
      local name = vim.api.nvim_buf_get_name(buf)
      if name == '' or name:match '^%a[%w+.-]*://' then return end
      local dir = vim.fs.dirname(name)
      while dir and vim.fn.isdirectory(dir) == 0 do
        local parent = vim.fs.dirname(dir)
        if parent == dir then return end
        dir = parent
      end
      local root = vim.fs.root(dir, { { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.venv', '.git' } })
      on_dir(root or dir)
    end,
    on_attach = function(client)
      client.server_capabilities.hoverProvider = false -- hover comes from ty
    end,
  },
  gopls = {},
  ts_ls = {},
  eslint = {},
  taplo = {
    settings = {
      evenBetterToml = {
        schema = {
          associations = { ['pyproject\\.toml$'] = 'https://json.schemastore.org/pyproject.json' },
        },
      },
    },
  },
  html = {},
  cssls = {},
  jsonls = {},
  yamlls = {
    settings = {
      yaml = {
        schemas = {
          ['https://json.schemastore.org/github-workflow.json'] = '.github/workflows/*.{yml,yaml}',
        },
      },
    },
  },
  dockerls = {},
  sqls = {},
  buf_ls = {},

  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
      end

      local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
      client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
        runtime = {
          version = 'LuaJIT',
          path = { 'lua/?.lua', 'lua/?/init.lua' },
        },
        workspace = {
          checkThirdParty = false,
          library = vim.api.nvim_get_runtime_file('', true),
        },
      })
    end,
    ---@type lspconfig.settings.lua_ls
    settings = {
      Lua = {
        format = { enable = false }, -- Disable formatting (formatting is done by stylua)
      },
    },
  },
}

vim.pack.add {
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
}

require('mason').setup {}

require('mason-lspconfig').setup {
  automatic_enable = false, -- Change this to true if you want to automatically enable servers that are installed manually (e.g. via :Mason / :MasonInstall)
}

local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  'goimports',
  'stylua',
  'prettier',
  'delve',
  'debugpy',
})

require('mason-tool-installer').setup { ensure_installed = ensure_installed }

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end
