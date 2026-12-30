vim.pack.add { 'https://github.com/SmiteshP/nvim-navic' }
local navic = require 'nvim-navic'
navic.setup { lsp = { auto_attach = true, preference = { 'ty', 'gopls', 'ts_ls', 'lua_ls' } } }

local M = {}
function M.path()
  local win = tonumber(vim.g.statusline_winid) or 0
  local buf = vim.api.nvim_win_get_buf(win)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == '' then return '[No Name]' end
  if vim.api.nvim_win_get_width(win) < 60 then return vim.fn.fnamemodify(name, ':t') end
  local parts = { vim.fn.fnamemodify(name, ':~:.') }
  if navic.is_available(buf) then
    for _, symbol in ipairs(navic.get_data(buf) or {}) do
      parts[#parts + 1] = symbol.name
    end
  end
  return table.concat(parts, ' › ')
end

local bar = "%<%{v:lua.require'custom.plugins.ui'.path()}"
local function refresh()
  local file = vim.bo.buftype == ''
  if vim.w.show_path and file and vim.wo.winbar == '' then
    vim.wo.winbar = bar
  elseif vim.wo.winbar == bar and not (file and vim.w.show_path) then
    vim.wo.winbar = ''
  end
  if vim.w.relative_numbers ~= nil then vim.wo.relativenumber = file and vim.w.relative_numbers and vim.fn.mode() == 'n' end
end

vim.keymap.set('n', '<leader>up', function()
  vim.w.show_path = not vim.w.show_path
  refresh()
end, { desc = 'Toggle file path and symbols' })
vim.keymap.set('n', '<leader>un', function()
  vim.w.relative_numbers = not vim.w.relative_numbers
  refresh()
end, { desc = 'Toggle relative numbers in Normal mode' })

local group = vim.api.nvim_create_augroup('custom-ui', { clear = true })
vim.api.nvim_create_autocmd({ 'ModeChanged', 'BufWinEnter', 'WinEnter' }, { group = group, callback = refresh })
vim.api.nvim_create_autocmd({ 'WinLeave', 'InsertEnter' }, {
  group = group,
  callback = function()
    if vim.w.relative_numbers then vim.wo.relativenumber = false end
  end,
})
return M
