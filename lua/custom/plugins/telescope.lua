---@type (string | vim.pack.Spec)[]
local telescope_plugins = {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/nvim-telescope/telescope-ui-select.nvim',
}
if vim.fn.executable 'make' == 1 then table.insert(telescope_plugins, 'https://github.com/nvim-telescope/telescope-fzf-native.nvim') end

vim.pack.add(telescope_plugins)

local search = require 'custom.search'
local builtin = require 'telescope.builtin'

require('telescope').setup {
  extensions = { ['ui-select'] = { require('telescope.themes').get_dropdown() } },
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

pcall(require('telescope').load_extension, 'fzf')
pcall(require('telescope').load_extension, 'ui-select')

vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = 'Search help' })
vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = 'Search keymaps' })
vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = 'Search current word' })
vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = 'Search diagnostics' })
vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = 'Search resume' })
vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = 'Search commands' })

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
  callback = function(event)
    local buf = event.buf

    vim.keymap.set('n', 'gr', builtin.lsp_references, { buffer = buf, desc = 'Goto references' })

    vim.keymap.set('n', 'gI', builtin.lsp_implementations, { buffer = buf, desc = 'Goto implementation' })

    vim.keymap.set('n', 'gd', builtin.lsp_definitions, { buffer = buf, desc = 'Goto definition' })

    vim.keymap.set('n', 'gy', builtin.lsp_type_definitions, { buffer = buf, desc = 'Goto type definition' })
  end,
})

vim.keymap.set(
  'n',
  '<leader>sb',
  function()
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 10,
      previewer = false,
    })
  end,
  { desc = 'Search in current buffer' }
)

vim.keymap.set(
  'n',
  '<leader>s/',
  function()
    builtin.live_grep {
      grep_open_files = true,
      prompt_title = 'Live Grep in Open Files',
    }
  end,
  { desc = 'Search in open files' }
)

vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true } end, { desc = 'Search Neovim config' })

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
