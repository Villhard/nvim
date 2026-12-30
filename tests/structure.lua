return function(check, buffer, keys, lines)
  local function at(line, col) vim.api.nvim_win_set_cursor(0, { line, col or 0 }) end
  local function selected(seq)
    keys(seq)
    local mode = vim.fn.mode()
    if mode == 'n' then return end
    local text = vim.fn.getregion(vim.fn.getpos 'v', vim.fn.getpos '.', { type = mode })
    keys '<Esc>'
    return table.concat(text, '\n')
  end
  local function text() return table.concat(lines(), '\n') end
  local function load(ft, code) buffer(ft, vim.split(code, '\n', { plain = true })) end
  local function cursor() return vim.api.nvim_win_get_cursor(0) end
  vim.o.clipboard = ''
  local guide = 'class Mailer:\n    @retry\n    def send(self, user, message):\n        address = lookup(user)\n        return deliver(address, message)'
  load('python', guide)
  for seq, expected in pairs {
    vif = 'address, message',
    vaf = 'deliver(address, message)',
    viF = '        address = lookup(user)\n        return deliver(address, message)',
    vaF = guide:match '\n(.*)',
    vic = guide:match '\n(.*)',
    vac = guide,
  } do
    at(5, 23)
    check('guide ' .. seq, selected(seq), expected)
  end
  load('python', 'send(user, render(title, body), priority)')
  at(1, 11)
  keys ' c]'
  check('guide swap', text(), 'send(user, priority, render(title, body))')
  local method = '    @traced\n    def run(self):\n        return send(user, value)'
  local class = '@decorate\nclass Client:\n' .. method
  load('python', class .. '\n\ndef other():\n    pass')
  at(5, 21)
  check('python method', selected 'vaF', method)
  check('python body', selected 'viF', '        return send(user, value)')
  check('call', selected 'vaf', 'send(user, value)')
  check('arguments', selected 'vif', 'user, value')
  keys 'yac'
  check('decorated class', vim.fn.getreg '"', class .. '\n')
  at(3, 4)
  keys ']f'
  check('next function', cursor(), { 7, 0 })
  keys '[f'
  check('prev function', cursor(), { 3, 4 })
  keys 'daF'
  check('delete decorated method', lines(), { '@decorate', 'class Client:', '', 'def other():', '    pass' })
  load('python', 'def outer():\n    def inner():\n        pass\n    return inner()')
  at(3, 8)
  check('nested', selected 'vaF', '    def inner():\n        pass')
  load('go', 'package p\ntype C struct { x int }\nfunc (c C) Run() {\n\twork()\n}\nfunc empty() {}')
  at(2)
  check('struct', selected 'vac', 'type C struct { x int }')
  at(4, 1)
  check('go method', selected 'vaF', 'func (c C) Run() {\n\twork()\n}')
  check('go body', selected 'viF', '\twork()')
  at(6)
  check('empty', selected 'viF', nil)
  check('empty outer', selected 'vaF', 'func empty() {}')
  load('go', 'package p\ntype (\n A struct{}\n B struct{}\n)')
  at(4, 1)
  check('single grouped struct', selected 'vac', ' B struct{}')
  load('typescript', 'function a() {} function b() {}')
  at(1, 10)
  check('single inline function', selected 'vaF', 'function a() {}')
  check('empty inline', selected 'viF', nil)
  load('python', 'f(a, # note\n  b)')
  at(1, 2)
  keys ' c]'
  check('protect comment', text(), 'f(a, # note\n  b)')
  at(1, 3)
  keys ']x'
  check('from separator', cursor(), { 2, 2 })
  load('python', 'f(value, key=1, other=2)')
  at(1, 2)
  keys ' c]'
  check('positional before keyword', text(), 'f(value, key=1, other=2)')
  keys ']x c]'
  check('swap keywords', text(), 'f(value, other=2, key=1)')
  load('go', 'package p\nfunc f() { g(x, ys...) }')
  at(2, 13)
  keys ' c]'
  check('variadic stays last', text(), 'package p\nfunc f() { g(x, ys...) }')
  for _, key in ipairs { '[a', ']a', '[A', ']A' } do
    check('keep ' .. key, vim.fn.maparg(key, 'n', false, true).buffer, 0)
  end
  for _, ft in ipairs { 'typescript', 'typescriptreact' } do
    load(ft, 'class C {\n  @memo\n  run() { return 1; }\n}\nexport const inc = (x: number) => x + 1;')
    at(3, 6)
    check(ft .. ' method', selected 'vaF', '  @memo\n  run() { return 1; }')
    check(ft .. ' inline body', selected 'viF', 'return 1;')
    at(5, 20)
    check(ft .. ' arrow', selected 'vaF', 'export const inc = (x: number) => x + 1;')
    check(ft .. ' expression', selected 'viF', 'x + 1')
  end
  for _, ft in ipairs { 'python', 'go', 'typescript' } do
    local prefix = ft == 'go' and 'package p\nfunc f() {\n' or ''
    local suffix = ft == 'go' and '\n}' or ''
    local row = ft == 'go' and 3 or 1
    local call = 'send(first,\n    wrap(a, b),\n    last)'
    load(ft, prefix .. call .. suffix)
    at(row, 5)
    keys ']x'
    check(ft .. ' next arg', cursor(), { row + 1, 4 })
    keys ' c]'
    check(ft .. ' swap forward', text(), prefix .. 'send(first,\n    last,\n    wrap(a, b))' .. suffix)
    keys ' c['
    check(ft .. ' swap back', text(), prefix .. call .. suffix)
    keys '[x'
    check(ft .. ' prev arg', cursor(), { row, 5 })
    keys ' c['
    check(ft .. ' boundary', text(), prefix .. call .. suffix)
    at(row + 1, 9)
    keys ' c]'
    check(ft .. ' nested arg', vim.fn.getline(row + 1), '    wrap(b, a),')
    keys 'u'
    check(ft .. ' undo', text(), prefix .. call .. suffix)
  end
end
