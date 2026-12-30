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

vim.keymap.set('n', '<leader>dc', dap.continue, { desc = 'Debug: start / continue' })
vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = 'Debug: toggle breakpoint' })
vim.keymap.set('n', '<leader>do', dap.step_over, { desc = 'Debug: step over' })
vim.keymap.set('n', '<leader>di', dap.step_into, { desc = 'Debug: step into' })
vim.keymap.set('n', '<leader>dO', dap.step_out, { desc = 'Debug: step out' })
vim.keymap.set('n', '<leader>dt', dap.terminate, { desc = 'Debug: terminate' })
vim.keymap.set('n', '<leader>du', dapui.toggle, { desc = 'Debug: toggle UI' })
vim.keymap.set('n', '<leader>dr', dap.run_last, { desc = 'Debug: repeat last launch' })
vim.keymap.set({ 'n', 'x' }, '<leader>de', function() dapui.eval() end, { desc = 'Debug: evaluate expression' })
vim.keymap.set('n', '<leader>dB', function()
  vim.ui.input({ prompt = 'Breakpoint condition: ' }, function(condition)
    if condition and vim.trim(condition) ~= '' then dap.set_breakpoint(condition) end
  end)
end, { desc = 'Debug: conditional breakpoint' })
vim.keymap.set('n', '<leader>dC', function()
  if vim.fn.confirm('Clear all breakpoints?', '&Yes\n&No', 2) == 1 then dap.clear_breakpoints() end
end, { desc = 'Debug: clear all breakpoints' })
