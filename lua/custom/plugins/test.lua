vim.pack.add {
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/nvim-neotest/neotest',
  'https://github.com/nvim-neotest/neotest-python',
  'https://github.com/fredrikaverpil/neotest-golang',
}

local neotest = require 'neotest'
neotest.setup {
  adapters = {
    require 'neotest-python' { runner = 'pytest' },
    require 'neotest-golang' {},
  },
}

vim.keymap.set('n', '<leader>tr', neotest.run.run, { desc = 'Test: run nearest' })
vim.keymap.set('n', '<leader>tt', function() neotest.run.run(vim.fn.expand '%') end, { desc = 'Test: run file' })
vim.keymap.set('n', '<leader>ts', neotest.summary.toggle, { desc = 'Test: toggle summary' })
vim.keymap.set('n', '<leader>to', function() neotest.output.open { enter = true } end, { desc = 'Test: show output' })
vim.keymap.set('n', '<leader>td', function() neotest.run.run { strategy = 'dap' } end, { desc = 'Test: debug nearest' })
vim.keymap.set('n', '<leader>tl', neotest.run.run_last, { desc = 'Test: repeat last run' })
vim.keymap.set('n', '<leader>tS', function() neotest.run.stop { interactive = true } end, { desc = 'Test: stop running test' })
