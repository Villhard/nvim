local M = {}

-- 'langmap' does not translate the keys of a multi-key mapping (<Space>ц never matches <leader>w),
-- so every <leader> mapping is also registered with its Russian-layout keys.
local ru_keys = {
  w = 'ц',
  b = 'и',
  d = 'в',
  c = 'с',
  o = 'щ',
  e = 'у',
  f = 'а',
  p = 'з',
  R = 'К',
  [';'] = 'ж',
  g = 'п',
  r = 'к',
  s = 'ы',
  i = 'ш',
  u = 'г',
  x = 'ч',
  a = 'ф',
}

---@param keys string keys after <leader>
---@param rhs string|function
---@param desc string
function M.leader_map(keys, rhs, desc)
  vim.keymap.set('n', '<leader>' .. keys, rhs, { desc = desc })
  local ru = keys:gsub('.', ru_keys)
  if ru ~= keys then vim.keymap.set('n', '<leader>' .. ru, rhs, { desc = desc }) end
end

return M
