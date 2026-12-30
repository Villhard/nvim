vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

vim.keymap.set({ 'i', 'x', 'n', 's' }, '<C-s>', '<cmd>w<CR><esc>', { desc = 'Save file' })

vim.keymap.set('i', '<M-BS>', '<C-w>', { desc = 'Delete previous word' })

vim.keymap.set('n', '<leader>ce', function() vim.diagnostic.open_float { scope = 'cursor' } end, { desc = 'Diagnostic at cursor' })
vim.keymap.set('n', '<leader>cl', '<cmd>lsp restart<CR>', { desc = 'Restart LSP for buffer' })
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },

  virtual_text = false,
  virtual_lines = false,

  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float {
        bufnr = bufnr,
        scope = 'cursor',
        focus = false,
      }
    end,
  },
}

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<leader>-', '<cmd>split<CR>', { desc = 'Split window below' })
vim.keymap.set('n', '<leader>|', '<cmd>vsplit<CR>', { desc = 'Split window right' })
