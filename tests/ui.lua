return function(check, buffer, keys)
  buffer('text', { 'line' })
  vim.api.nvim_buf_set_name(0, vim.fn.tempname() .. '/' .. string.rep('long/', 25) .. 'demo.txt')
  check('default bar', vim.wo.winbar, '')
  check('default numbers', vim.wo.relativenumber, false)
  keys ' up'
  local function render() return vim.api.nvim_eval_statusline(vim.wo.winbar, { use_winbar = true, maxwidth = 45 }).str end
  check('long path without LSP', render():sub(-8), 'demo.txt')
  keys ' un'
  check('relative on', vim.wo.relativenumber, true)
  local insert_relative
  vim.api.nvim_create_autocmd('InsertEnter', { once = true, callback = function() insert_relative = vim.wo.relativenumber end })
  keys 'i<Esc>'
  check('absolute in insert', insert_relative, false)
  keys 'v'
  check('absolute in visual', vim.wo.relativenumber, false)
  keys '<Esc>'
  check('relative again', vim.wo.relativenumber, true)
  vim.cmd 'vsplit'
  vim.cmd 'vertical resize 30'
  keys ' up'
  check('narrow split', render(), 'demo.txt')
  vim.cmd 'close'
  keys ' up un'
  check('bar off', vim.wo.winbar, '')
  check('relative off', vim.wo.relativenumber, false)
end
