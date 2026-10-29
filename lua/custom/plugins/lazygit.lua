vim.pack.add { 'https://github.com/kdheepak/lazygit.nvim' }

require('custom.leader').leader_map('eg', '<cmd>LazyGit<CR>', 'Lazygit')
