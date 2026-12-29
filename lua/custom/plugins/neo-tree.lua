vim.pack.add {
  'https://github.com/MunifTanjim/nui.nvim',
  'https://github.com/nvim-neo-tree/neo-tree.nvim',
}

require('neo-tree').setup {
  window = {
    mappings = {
      ['<space>'] = 'none',
      ['<leader>y'] = {
        function(state)
          local node = state.tree:get_node()
          if node and node.path then
            vim.fn.setreg('+', node.path, 'v')
          end
        end,
        desc = 'Copy absolute path',
      },
    },
  },
  source_selector = {
    winbar = true,
    statusline = false,
    sources = {
      { source = 'filesystem', display_name = ' Files ' },
      { source = 'buffers', display_name = ' Buffers ' },
      { source = 'git_status', display_name = ' Git ' },
    },
  },
  filesystem = {
    follow_current_file = { enabled = true, leave_dirs_open = true },
    filtered_items = {
      visible = false,
      hide_dotfiles = false,
      hide_gitignored = false,
      hide_ignored = false,
      hide_by_name = {
        '.DS_Store', 'thumbs.db', '.git',
        '.mypy_cache', '.pytest_cache', '.ruff_cache',
        '.venv', '.vscode', '__pycache__', 'node_modules', 'venv',
      },
      hide_by_pattern = {
        '*/docs/nxs/briefs/archive',
        '*/docs/nxs/plans/completed',
      },
    },
  },
}

vim.keymap.set('n', '<leader>e', '<cmd>Neotree toggle reveal<CR>', { desc = 'Explorer (Neo-tree)' })
