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

vim.keymap.set('n', '<leader>xx', neotest.run.run, { desc = 'Test: run nearest' })
vim.keymap.set('n', '<leader>xf', function() neotest.run.run(vim.fn.expand '%') end, { desc = 'Test: run file' })
vim.keymap.set('n', '<leader>xs', neotest.summary.toggle, { desc = 'Test: toggle summary' })
vim.keymap.set('n', '<leader>xo', function() neotest.output.open { enter = true } end, { desc = 'Test: show output' })
