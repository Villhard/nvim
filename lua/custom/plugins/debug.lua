vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/rcarriga/nvim-dap-ui',
  'https://github.com/leoluz/nvim-dap-go',
  'https://github.com/mfussenegger/nvim-dap-python',
}

local dap = require 'dap'
local dapui = require 'dapui'

dapui.setup {}

dap.listeners.after.event_initialized['dapui'] = dapui.open
dap.listeners.before.event_terminated['dapui'] = dapui.close
dap.listeners.before.event_exited['dapui'] = dapui.close

require('dap-go').setup {}
require('dap-python').setup(vim.fn.stdpath 'data' .. '/mason/packages/debugpy/venv/bin/python')

vim.keymap.set('n', '<leader>dd', dap.continue, { desc = 'Debug: start' })
vim.keymap.set('n', '<leader>dc', dap.continue, { desc = 'Debug: continue' })
vim.keymap.set('n', '<leader>ds', dap.terminate, { desc = 'Debug: stop' })
vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = 'Debug: toggle breakpoint' })
vim.keymap.set('n', '<leader>do', dap.step_over, { desc = 'Debug: step over' })
vim.keymap.set('n', '<leader>di', dap.step_into, { desc = 'Debug: step into' })
vim.keymap.set('n', '<leader>du', dap.step_out, { desc = 'Debug: step out' })
vim.keymap.set('n', '<leader>ed', dapui.toggle, { desc = 'Debug: toggle UI' })
