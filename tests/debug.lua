return function(check, buffer, keys)
  buffer('python', { 'x = 1' })
  local dap, ui, test = require 'dap', require 'dapui', require('neotest').run
  local called = {}
  local function intercept(obj, name, key)
    local original = obj[name]
    obj[name] = function(arg) called[name] = arg or true end
    keys(key)
    obj[name] = original
  end
  intercept(test, 'run', ' td')
  check('debug nearest', called.run, { strategy = 'dap' })
  intercept(test, 'stop', ' tS')
  check('stop picker', called.stop, { interactive = true })
  intercept(ui, 'eval', ' de')
  check('inspect', called.eval, true)
  check('repeat test', vim.fn.maparg(' tl', 'n', false, true).callback == test.run_last, true)
  check('repeat debug', vim.fn.maparg(' dr', 'n', false, true).callback == dap.run_last, true)
  local input, confirm = vim.ui.input, vim.fn.confirm
  vim.ui.input = function(_, done) done 'x == 1' end
  keys ' dB'
  vim.ui.input = input
  local function points() return require('dap.breakpoints').get(vim.api.nvim_get_current_buf())[vim.api.nvim_get_current_buf()] or {} end
  check('condition', points()[1].condition, 'x == 1')
  vim.fn.confirm = function() return 2 end
  keys ' dC'
  check('cancel clear', #points(), 1)
  vim.fn.confirm = function() return 1 end
  keys ' dC'
  check('clear', #points(), 0)
  vim.fn.confirm = confirm
end
