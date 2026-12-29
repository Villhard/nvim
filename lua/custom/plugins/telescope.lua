-- Paths hidden from pickers. Three forms because each tool filters differently:
--   search_ignore_patterns — Lua patterns for telescope's file_ignore_patterns
--   find_files_command      — fd --exclude args for find_files
--   rg_search_args          — ripgrep --glob args for grep pickers
local search_ignore_patterns = {
  '%.DS_Store$',
  '%.git/',
  'docs/nxs/briefs/archive/',
  'docs/nxs/plans/completed/',
  '%.mypy_cache/',
  '%.pytest_cache/',
  '%.ruff_cache/',
  '%.venv/',
  '%.vscode/',
  '__pycache__/',
  'node_modules/',
  'venv/',
}

local find_files_command = {
  'fd',
  '--type',
  'f',
  '--hidden',
  '--no-ignore',
  '--exclude',
  '.DS_Store',
  '--exclude',
  '.git',
  '--exclude',
  'docs/nxs/briefs/archive',
  '--exclude',
  'docs/nxs/plans/completed',
  '--exclude',
  '.mypy_cache',
  '--exclude',
  '.pytest_cache',
  '--exclude',
  '.ruff_cache',
  '--exclude',
  '.venv',
  '--exclude',
  '.vscode',
  '--exclude',
  '__pycache__',
  '--exclude',
  'node_modules',
  '--exclude',
  'venv',
}

local rg_search_args = {
  '--hidden',
  '--no-ignore',
  '--glob',
  '!**/.DS_Store',
  '--glob',
  '!**/.git/**',
  '--glob',
  '!**/docs/nxs/briefs/archive/**',
  '--glob',
  '!**/docs/nxs/plans/completed/**',
  '--glob',
  '!**/.mypy_cache/**',
  '--glob',
  '!**/.pytest_cache/**',
  '--glob',
  '!**/.ruff_cache/**',
  '--glob',
  '!**/.venv/**',
  '--glob',
  '!**/.vscode/**',
  '--glob',
  '!**/__pycache__/**',
  '--glob',
  '!**/node_modules/**',
  '--glob',
  '!**/venv/**',
}

require('telescope').setup {
  defaults = {
    file_ignore_patterns = search_ignore_patterns,
    layout_strategy = 'flex',
    sorting_strategy = 'ascending',
    path_display = { 'filename_first' },
    layout_config = {
      width = 0.9,
      height = 0.85,
      prompt_position = 'top',
      horizontal = { preview_width = 0.55 },
      vertical = { preview_height = 0.45 },
      flex = { flip_columns = 120, flip_lines = 40 },
    },
  },
  pickers = {
    find_files = { find_command = find_files_command },
    live_grep = { additional_args = function() return rg_search_args end },
    grep_string = { additional_args = function() return rg_search_args end },
  },
}

vim.keymap.set('n', '<leader><space>', '<cmd>Telescope find_files<CR>', { desc = 'Find files' })
vim.keymap.set('n', '<leader>ff', '<cmd>Telescope find_files<CR>', { desc = 'Find files' })
vim.keymap.set('n', '<leader>,', '<cmd>Telescope buffers<CR>', { desc = 'Buffers' })
vim.keymap.set('n', '<leader>fb', '<cmd>Telescope buffers<CR>', { desc = 'Buffers' })
vim.keymap.set('n', '<leader>fr', '<cmd>Telescope oldfiles<CR>', { desc = 'Recent files' })
vim.keymap.set('n', '<leader>/', '<cmd>Telescope live_grep<CR>', { desc = 'Grep project' })
vim.keymap.set('n', '<leader>sg', '<cmd>Telescope live_grep<CR>', { desc = 'Grep project' })
vim.keymap.set('n', '<leader>ss', '<cmd>Telescope lsp_document_symbols<CR>', { desc = 'Document symbols' })
vim.keymap.set('n', '<leader>sS', '<cmd>Telescope lsp_dynamic_workspace_symbols<CR>', { desc = 'Workspace symbols' })
