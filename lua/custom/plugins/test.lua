vim.pack.add {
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

local leader_map = require('custom.leader').leader_map
leader_map('xx', neotest.run.run, 'Test: run nearest')
leader_map('xf', function() neotest.run.run(vim.fn.expand '%') end, 'Test: run file')
leader_map('xs', neotest.summary.toggle, 'Test: toggle summary')
leader_map('xo', function() neotest.output.open { enter = true } end, 'Test: show output')
