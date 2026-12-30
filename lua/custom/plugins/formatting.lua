local project_ruff = require 'custom.project_ruff'

vim.pack.add { 'https://github.com/stevearc/conform.nvim' }
local formatters_by_ft = {
  lua = { 'stylua' },
  python = { 'ruff_fix', 'ruff_format' },
  go = { 'goimports' },
  javascript = { 'prettier' },
  javascriptreact = { 'prettier' },
  typescript = { 'prettier' },
  typescriptreact = { 'prettier' },
  html = { 'prettier' },
  css = { 'prettier' },
  json = { 'prettier' },
  jsonc = { 'prettier' },
  yaml = { 'prettier' },
}

require('conform').setup {
  notify_on_error = true,
  formatters = {
    ruff_fix = { command = project_ruff },
    ruff_format = { command = project_ruff },
  },
  format_on_save = function(bufnr)
    if vim.b[bufnr].disable_autoformat then return end
    if formatters_by_ft[vim.bo[bufnr].filetype] then
      return { timeout_ms = 1000 }
    else
      return nil
    end
  end,
  default_format_opts = {
    lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
  },
  formatters_by_ft = formatters_by_ft,
}

vim.keymap.set('n', '<leader>uf', function()
  if not formatters_by_ft[vim.bo.filetype] then return vim.notify 'No format-on-save for this filetype' end
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  vim.notify('Format on save: ' .. (vim.b.disable_autoformat and 'off' or 'on'))
end, { desc = 'Toggle format on save for buffer' })

vim.keymap.set({ 'n', 'x' }, '<leader>cf', function()
  local mode = vim.fn.mode()
  local opts = { async = true }
  if vim.bo.filetype == 'python' and mode ~= 'n' then
    if mode == '\22' then
      vim.notify('Ruff needs a character or line selection', vim.log.levels.WARN)
      return
    end
    opts.formatters = { 'ruff_format' }
  end
  require('conform').format(opts)
end, { desc = 'Format buffer or selection' })
