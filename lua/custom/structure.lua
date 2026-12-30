local M = {}
local api = vim.api
local languages = { python = true, go = true, typescript = true, tsx = true }

local function tree()
  local lang = vim.treesitter.language.get_lang(vim.bo.filetype)
  if not languages[lang] or not vim.treesitter.language.add(lang) then return end
  local parsed = vim.treesitter.get_parser(0, lang):parse()[1]
  if parsed then return parsed:root(), lang end
end

-- Include decorators and standalone bindings, but never swallow other declarators.
local function bounds(node)
  local parent = node:parent()
  if parent:type() == 'decorated_definition' then node = parent end
  if parent:type() == 'type_declaration' and parent:named_child_count() == 1 then node = parent end
  if parent:type() == 'variable_declarator' then
    local declaration = parent:parent()
    if declaration:named_child_count() == 1 then node = declaration end
  end
  if node:parent():type() == 'export_statement' then node = node:parent() end
  local first = node
  while first:prev_named_sibling() and first:prev_named_sibling():type() == 'decorator' do
    first = first:prev_named_sibling()
  end
  return first, node
end

local function region(first, last)
  if not first or not last then return end
  local row, col = first:start()
  local erow, ecol = last:end_()
  -- Go statement lists end at the start of the closing brace line.
  if ecol == 0 and erow > row then
    erow = erow - 1
    ecol = #vim.fn.getline(erow + 1)
  end
  local before = vim.fn.getline(row + 1):sub(1, col)
  local after = vim.fn.getline(erow + 1):sub(ecol + 1)
  local whole = before:match '^%s*$' and after:match '^%s*$'
  return { from = { line = row + 1, col = col + 1 }, to = { line = erow + 1, col = ecol }, vis_mode = whole and 'V' or 'v' }
end

local function definitions(kind, visit)
  local root, lang = tree()
  if not root then return end
  local query = vim.treesitter.query.get(lang, 'textobjects')
  for id, node in query:iter_captures(root, 0) do
    if query.captures[id] == kind then visit(node, bounds(node)) end
  end
end

local function object(ai, id)
  local line, col = vim.fn.line '.' - 1, vim.fn.col '.' - 1
  local best, outer, size
  definitions(id == 'F' and 'function.outer' or 'class.outer', function(node, first, last)
    local sr, sc, sb = first:start()
    local er, ec, eb = last:end_()
    if line < sr or line > er or (line == er and col >= ec) then return end
    if line == sr and col < sc and vim.fn.getline('.'):sub(1, sc):find '%S' then return end
    if not size or eb - sb < size then
      best, outer, size = node, region(first, last), eb - sb
    end
  end)
  if not best or ai == 'a' then return outer end
  local body = best:field('body')[1]
  if not body and best:type() == 'type_spec' then body = best:field('type')[1]:named_child(0) end
  if not body then return end
  if body:child(0) and body:child(0):type() == '{' then
    if body:named_child_count() == 0 then return end
    return region(body:named_child(0), body:named_child(body:named_child_count() - 1))
  end
  return region(body, body)
end
M.objects = { F = object, c = object }

local function jump(direction)
  local cursor = api.nvim_win_get_cursor(0)
  local origin = api.nvim_buf_get_offset(0, cursor[1] - 1) + cursor[2]
  local target, distance
  definitions('function.outer', function(_, first)
    local row, col, byte = first:start()
    local delta = direction * (byte - origin)
    if delta > 0 and (not distance or delta < distance) then
      target, distance = { row + 1, col }, delta
    end
  end)
  if target then
    vim.cmd "normal! m'"
    api.nvim_win_set_cursor(0, target)
  end
end

local function swap(a, b, direction)
  -- A swap must not put positional arguments after keywords or move Go's ... away from the end.
  local left, right = a:type(), b:type()
  if
    right == 'variadic_argument'
    or (right == 'keyword_argument' and left ~= 'keyword_argument' and left ~= 'dictionary_splat' and left ~= 'list_splat')
    or (right == 'dictionary_splat' and left ~= 'keyword_argument' and left ~= 'dictionary_splat')
  then
    return vim.notify('Invalid argument order', vim.log.levels.WARN)
  end
  local sr, sc = a:start()
  local ar, ac = a:end_()
  local br, bc = b:start()
  local er, ec = b:end_()
  local gap = table.concat(api.nvim_buf_get_text(0, ar, ac, br, bc, {}), '\n')
  if not gap:match '^%s*,%s*$' then return vim.notify('Cannot swap across comments or other syntax', vim.log.levels.WARN) end
  local prefix = vim.treesitter.get_node_text(b, 0) .. gap
  local replacement = prefix .. vim.treesitter.get_node_text(a, 0)
  api.nvim_buf_set_text(0, sr, sc, er, ec, vim.split(replacement, '\n', { plain = true }))
  local parts = vim.split(direction == 1 and prefix or '', '\n', { plain = true })
  api.nvim_win_set_cursor(0, { sr + #parts, (#parts == 1 and sc or 0) + #parts[#parts] })
end

local function argument(direction, exchange)
  local root = tree()
  if not root then return end
  local row, col = vim.fn.line '.' - 1, vim.fn.col '.' - 1
  local list = root:named_descendant_for_range(row, col, row, col)
  while list and list:type() ~= 'argument_list' and list:type() ~= 'arguments' do
    list = list:parent()
  end
  if not list or list:has_error() then return end
  local args, index, preceding = {}, nil, 0
  for child in list:iter_children() do
    if child:named() and child:type() ~= 'comment' then
      table.insert(args, child)
      local r, c = child:start()
      if r < row or (r == row and c <= col) then preceding = #args end
      if vim.treesitter.is_in_node_range(child, row, col) then index = #args end
    end
  end
  if not index then
    if exchange then return end
    index = direction == 1 and preceding or preceding + 1
  end
  local next_arg = args[index + direction]
  if not next_arg then return end
  if exchange then
    local left = math.min(index, index + direction)
    return swap(args[left], args[left + 1], direction)
  end
  local r, c = next_arg:start()
  api.nvim_win_set_cursor(0, { r + 1, c })
end

api.nvim_create_autocmd('FileType', {
  pattern = { 'python', 'go', 'typescript', 'typescriptreact' },
  callback = function(ev)
    local function map(lhs, fn, desc) vim.keymap.set('n', lhs, fn, { buffer = ev.buf, desc = desc }) end
    for _, direction in ipairs { -1, 1 } do
      local key = direction == 1 and ']' or '['
      local label = direction == 1 and 'next' or 'previous'
      map(key .. 'f', function() jump(direction) end, 'Go to ' .. label .. ' function')
      map(key .. 'x', function() argument(direction, false) end, 'Go to ' .. label .. ' argument')
      map('<leader>c' .. key, function() argument(direction, true) end, 'Swap with ' .. label .. ' argument')
    end
  end,
})
return M
