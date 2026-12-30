vim.api.nvim_clear_autocmds { group = 'custom-layout' }
local passed = 0
local function check(label, condition)
  assert(condition, label)
  passed = passed + 1
end

check('startup', vim.v.errmsg == '' and vim.g.mapleader == ' ')
local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath 'config' .. '/nvim-pack-lock.json'), '\n')).plugins
for _, plugin in ipairs(vim.pack.get()) do
  local name = plugin.spec.name
  local head = vim.system({ 'git', '-C', plugin.path, 'rev-parse', 'HEAD' }, { text = true }):wait()
  check(name, plugin.active and lock[name] and head.code == 0 and vim.trim(head.stdout) == lock[name].rev)
  lock[name] = nil
end
check('all locked plugins loaded', next(lock) == nil)

local function client(name) return vim.lsp.get_clients({ bufnr = 0, name = name })[1] end
local function ready() return client 'ty' and client 'ruff' end
check('ty and Ruff attached', vim.wait(10000, ready))
local ty, ruff = client 'ty', client 'ruff'
check('ty hover', ty:supports_method 'textDocument/hover')
check('Ruff hover disabled', not ruff:supports_method 'textDocument/hover')
check('Ruff project root', vim.uv.fs_realpath(ruff.config.root_dir) == vim.uv.fs_realpath(vim.fn.expand '%:p:h'))
for _, lhs in ipairs { 'gd', 'gr', 'gy', 'gI', ' ca', ' cr' } do
  check(lhs, vim.fn.maparg(lhs, 'n', false, true).buffer == 1)
end
vim.api.nvim_win_set_cursor(0, { 4, 10 })
local params = vim.lsp.util.make_position_params(0, ty.offset_encoding)
local reply = ty:request_sync('textDocument/definition', params, 5000, 0)
check('ty definition', reply and reply.result and not vim.tbl_isempty(reply.result))
vim.cmd 'lsp restart'
check('both clients restarted', vim.wait(12000, function() return ready() and client('ty').id ~= ty.id and client('ruff').id ~= ruff.id end))
print(('startup and LSP: %d passed'):format(passed))
vim.cmd 'qa!'
