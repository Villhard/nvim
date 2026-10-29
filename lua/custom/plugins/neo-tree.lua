vim.pack.add {
  'https://github.com/MunifTanjim/nui.nvim',
  'https://github.com/nvim-neo-tree/neo-tree.nvim',
}

require('neo-tree').setup {}

require('custom.leader').leader_map('ee', '<cmd>Neotree toggle<CR>', 'Toggle file tree')
