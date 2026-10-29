-- Paths hidden from pickers. Three forms because each tool filters differently:
--   search_ignore_patterns — Lua patterns for telescope's file_ignore_patterns
--   find_files_command      — fd --exclude args for find_files
--   rg_search_args          — ripgrep --glob args for grep pickers
local search_ignore_patterns = {
  '%.DS_Store$',
  '%.git/',
  '%.claude/projects/',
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
  '.claude/projects',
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
  '!**/.claude/projects/**',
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
  },
  pickers = {
    find_files = { find_command = find_files_command },
    live_grep = { additional_args = function() return rg_search_args end },
    grep_string = { additional_args = function() return rg_search_args end },
  },
}

local leader_map = require('custom.leader').leader_map
leader_map('p', '<cmd>Telescope find_files<CR>', 'Find files')
leader_map('ef', '<cmd>Telescope live_grep<CR>', 'Grep project text')
leader_map('eo', '<cmd>Telescope lsp_document_symbols<CR>', 'Document symbols')
leader_map(';', '<cmd>Telescope lsp_document_symbols<CR>', 'Document symbols')
leader_map('R', '<cmd>Telescope lsp_dynamic_workspace_symbols<CR>', 'Workspace symbols')
