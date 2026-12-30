-- Run in a fresh headless instance with the installed config (see README).
local api = vim.api
local passed, failed = 0, 0
local function check(label, actual, expected)
  if vim.deep_equal(actual, expected) then
    passed = passed + 1
  else
    failed = failed + 1
    print(label, vim.inspect(actual), 'expected', vim.inspect(expected))
  end
end

-- Delay im-select responses deterministically without changing the macOS input source.
local system = vim.system
local queue = {}
vim.system = function(cmd, opts, callback)
  if cmd[1] ~= 'im-select' then return system(cmd, opts, callback) end
  table.insert(queue, { target = cmd[2], finish = callback })
end
local function event(name) api.nvim_exec_autocmds(name, { group = 'custom-layout' }) end
local function finish(layout)
  local request = assert(table.remove(queue, 1))
  request.finish { code = 0, stdout = layout or '' }
  vim.wait(10)
end
local ru, en = 'com.apple.keylayout.Russian', 'com.apple.keylayout.ABC'
event 'InsertLeave'
event 'FocusLost'
finish(ru)
check('stale read after blur', #queue, 0)
queue = {}
event 'FocusGained'
finish(en)
event 'InsertLeave'
event 'InsertEnter'
finish(ru)
check('immediate re-entry', #queue, 0)
queue = {}
event 'InsertLeave'
finish(ru)
check('switch to normal', queue[1] and queue[1].target, en)
event 'InsertEnter'
check('serialize pending switch', #queue, 1)
finish()
check('restore after pending switch', queue[1] and queue[1].target, ru)
finish()
check('idle', #queue, 0)
for _, name in ipairs { 'CmdlineLeave', 'TermLeave' } do
  event(name)
  finish(ru)
  check(name, queue[1] and queue[1].target, en)
  finish()
end
event 'InsertLeave'
event 'CmdlineLeave'
finish(ru)
check('superseded read', #queue, 1)
finish(ru)
finish()
event 'InsertEnter'
check('retain Insert language across command line', queue[1] and queue[1].target, ru)
if #queue > 0 then finish() end
event 'InsertLeave'
finish(ru)
event 'InsertEnter'
event 'FocusLost'
finish()
check('no queued restore after blur', #queue, 0)
api.nvim_clear_autocmds { group = 'custom-layout' }
vim.system = system

local function keys(seq) api.nvim_feedkeys(vim.keycode(seq), 'xt', false) end
local function buffer(ft, lines)
  vim.cmd 'enew!'
  api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.filetype = ft
end
for _, case in ipairs {
  { 'yaml', 'key:', 2 },
  { 'yaml', '  child:', 4 },
  { 'yaml', '- name: item', 2 },
  { 'yaml', '- job:', 4 },
  { 'yaml', '  - name: item', 4 },
  { 'yaml', 'name: item', 0 },
  { 'go', 'func f() {', 4 },
  { 'go', '\tif ok {', 8 },
  { 'html', '<div>', 2 },
  { 'html', '  <section>', 4 },
  { 'python', 'if ok:', 4 },
  { 'python', 'x = (', 4 },
} do
  buffer(case[1], { case[2] })
  keys 'ox<Esc>'
  check('o ' .. case[2], vim.fn.indent(2), case[3])
  buffer(case[1], { case[2] })
  keys 'A<CR>x<Esc>'
  check(case[2], vim.fn.indent(2), case[3])
  check(case[1] .. ' highlighting', vim.treesitter.highlighter.active[api.nvim_get_current_buf()] ~= nil, true)
end

for _, case in ipairs {
  { 'go', 'func f() {', '}', 4 },
  { 'html', '<div>', '</div>', 2 },
  { 'python', 'values = (', ')', 4 },
} do
  buffer(case[1], { case[2], 'x', case[3] })
  keys 'gg=G'
  check('inner ' .. case[1], vim.fn.indent(2), case[4])
  check('closing ' .. case[1], vim.fn.indent(3), 0)
end

local dir = vim.fn.tempname()
vim.fn.mkdir(dir)
local config = dir .. '/.editorconfig'
local yaml = dir .. '/example.yaml'
vim.fn.writefile({ 'root = true', '[*.yaml]', 'indent_style = space', 'indent_size = 4' }, config)
vim.fn.writefile({ 'key:' }, yaml)
vim.cmd('edit! ' .. vim.fn.fnameescape(yaml))
keys 'ox<Esc>'
check('YAML editorconfig', vim.fn.indent(2), 4)
vim.fn.delete(yaml)
vim.fn.delete(config)
local path = dir .. '/sample.py'
local input = { 'import os', '', 'x=1', 'y=2' }
buffer('python', input)
api.nvim_buf_set_name(0, path)
local function lines() return api.nvim_buf_get_lines(0, 0, -1, false) end
for _, selection in ipairs { 'GV', 'G0v$' } do
  api.nvim_buf_set_lines(0, 0, -1, false, input)
  keys(selection .. ' cf')
  vim.wait(2000, function() return vim.fn.getline(4) == 'y = 2' end)
  check('range ' .. selection, lines(), { 'import os', '', 'x=1', 'y = 2' })
  keys '<Esc>'
end
local format = require('conform').format
local calls = 0
require('conform').format = function() calls = calls + 1 end
keys 'G0<C-v>l cf'
keys '<Esc>'
require('conform').format = format
check('block selection cannot format the whole file', calls, 0)
keys ' cf'
vim.wait(2000, function() return vim.fn.getline(1) == 'x = 1' end)
check('whole buffer', lines(), { 'x = 1', 'y = 2' })
api.nvim_buf_set_lines(0, 0, -1, false, input)
vim.bo.undofile = false
vim.cmd 'silent write'
check('on save', vim.fn.readfile(path), { 'x = 1', 'y = 2' })
vim.fn.delete(path)
vim.fn.delete(dir, 'd')
print(('editor: %d passed, %d failed'):format(passed, failed))
vim.cmd(failed > 0 and 'cquit!' or 'qa!')
