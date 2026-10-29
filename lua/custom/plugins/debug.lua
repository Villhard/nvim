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

local leader_map = require('custom.leader').leader_map
leader_map('dd', dap.continue, 'Debug: start')
leader_map('dc', dap.continue, 'Debug: continue')
leader_map('ds', dap.terminate, 'Debug: stop')
leader_map('db', dap.toggle_breakpoint, 'Debug: toggle breakpoint')
leader_map('do', dap.step_over, 'Debug: step over')
leader_map('di', dap.step_into, 'Debug: step into')
leader_map('du', dap.step_out, 'Debug: step out')
leader_map('ed', dapui.toggle, 'Debug: toggle UI')
