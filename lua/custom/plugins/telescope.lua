local search = require 'custom.search'
local builtin = require 'telescope.builtin'

require('telescope').setup {
  defaults = {
    file_ignore_patterns = search.patterns,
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
    find_files = { find_command = function() return search.files(false) end },
    live_grep = { additional_args = function() return search.grep(false) end },
    grep_string = { additional_args = function() return search.grep(false) end },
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

vim.keymap.set('n', '<leader>fF', function() builtin.find_files { find_command = search.files(true) } end, { desc = 'Find files respecting ignore rules' })
vim.keymap.set('n', '<leader>sG', function() builtin.live_grep { additional_args = search.grep(true) } end, { desc = 'Grep respecting ignore rules' })

vim.pack.add { 'https://github.com/MagicDuck/grug-far.nvim' }
local grug = require 'grug-far'
grug.setup {
  engines = { ripgrep = { extraArgs = table.concat(search.grep(true), ' ') } },
}
vim.keymap.set('n', '<leader>sR', function() grug.open() end, { desc = 'Search and replace across files' })
