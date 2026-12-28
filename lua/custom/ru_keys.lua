local M = {}

---@type function|nil
local raw_set

-- 'langmap' does not translate the keys of a multi-key mapping (<Space>ц never matches <leader>w),
-- so every <leader>, g, [ and ] mapping of this config is also registered with its Russian-layout keys.
local en = [[qwertyuiop[]asdfghjkl;'zxcvbnm,./`QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>?~]]
local ru = 'йцукенгшщзхъфывапролджэячсмитьбю.ёЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ,Ё'

local ru_of = {}
local en_chars = vim.fn.split(en, '\\zs')
local ru_chars = vim.fn.split(ru, '\\zs')
for i, ch in ipairs(en_chars) do
  ru_of[ch] = ru_chars[i]
end

-- Translates plain characters of `keys`; <...> key notations stay as they are.
---@param keys string
---@return string
local function translate(keys)
  local out, i = {}, 1
  while i <= #keys do
    local special = keys:match('^<[^>]+>', i)
    if special then
      out[#out + 1] = special
      i = i + #special
    else
      local ch = keys:sub(i, i)
      out[#out + 1] = ru_of[ch] or ch
      i = i + 1
    end
  end
  return table.concat(out)
end

---@param lhs any
---@return string|nil
local function ru_lhs(lhs)
  if type(lhs) ~= 'string' then return nil end
  local rest = lhs:match '^<[Ll]eader>(.+)$'
  if rest then
    local ru_rest = translate(rest)
    return ru_rest ~= rest and '<leader>' .. ru_rest or nil
  end
  rest = lhs:match '^g(.+)$'
  if rest and rest:sub(1, 1) ~= '<' then return 'п' .. translate(rest) end
  local bracket, bracket_rest = lhs:match '^([%[%]])(.+)$'
  if bracket and bracket_rest:sub(1, 1) ~= '<' then return ru_of[bracket] .. translate(bracket_rest) end
end

-- Replaces vim.keymap.set so that mappings made by this config get a Russian twin.
-- Calls from plugin code (outside stdpath('config')) are left alone: their keys are not ours to change.
function M.setup()
  -- Kept across repeated setup() calls (:source init.lua) so the wrapper is never wrapped again.
  raw_set = raw_set or vim.keymap.set
  local config = vim.fn.stdpath 'config' .. '/'

  rawset(vim.keymap, 'set', function(mode, lhs, rhs, opts)
    raw_set(mode, lhs, rhs, opts)
    local source = debug.getinfo(2, 'S').source
    if source:sub(1, 1) ~= '@' or not vim.startswith(source:sub(2), config) then return end
    local twin = ru_lhs(lhs)
    if twin then raw_set(mode, twin, rhs, opts) end
  end)
end

return M
