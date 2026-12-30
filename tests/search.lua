-- Real fd, rg, Telescope and grug-far against a disposable repository.
local api, fn = vim.api, vim.fn
local root, cwd = fn.tempname(), fn.getcwd()
local passed = 0
local function check(label, actual, expected)
  assert(vim.deep_equal(actual, expected), label .. ': ' .. vim.inspect(actual) .. ' expected ' .. vim.inspect(expected))
  passed = passed + 1
end
local function keys(seq) api.nvim_feedkeys(vim.keycode(seq), 'xt', false) end
local function run()
  api.nvim_clear_autocmds { group = 'custom-layout' }
  fn.mkdir(root)
  vim.cmd.cd(root)
  assert(vim.system({ 'git', 'init', '-q', '--template=' }):wait().code == 0)
  fn.writefile({ 'ignored.py' }, '.gitignore')
  local visible = { '.hidden.py', 'main.py', 'readme.txt', 'src/pyvenv/util.py', 'my_node_modules/file.js', 'docs/nxs/plans/completed-old/test.py' }
  local excluded = {
    '.git/internal',
    '.DS_Store',
    '.venv/test.py',
    'src/venv/file.py',
    'node_modules/file.js',
    'docs/nxs/plans/completed/test.py',
    'nested/docs/nxs/plans/completed/test.py',
    'docs/nxs/briefs/archive/test.py',
    'nested/docs/nxs/briefs/archive/test.py',
  }
  local input = { 'old_1', 'old_2' }
  local search = require 'custom.search'
  local function hidden(file)
    for _, pattern in ipairs(search.patterns) do
      if file:find(pattern) then return true end
    end
    return false
  end
  for _, paths in ipairs { visible, excluded, { 'ignored.py' } } do
    for _, path in ipairs(paths) do
      fn.mkdir(fn.fnamemodify(path, ':h'), 'p')
      fn.writefile(input, path)
      check(path, hidden(path), paths == excluded)
      check('absolute ' .. path, hidden(root .. '/' .. path), paths == excluded)
    end
  end
  local tree = require('neo-tree.sources.manager').get_state('filesystem').filtered_items
  check('tree hides venv', not not tree.hide_by_name.venv, true)
  check('tree keeps pyvenv', not not tree.hide_by_name.pyvenv, false)
  check('tree thumbs', not not tree.hide_by_name['thumbs.db'], true)
  for _, path in ipairs { 'docs/nxs/briefs/archive', 'nested/docs/nxs/plans/completed', 'docs/nxs/plans/completed-old' } do
    check('tree ' .. path, require('neo-tree.utils').is_filtered_by_pattern(tree.hide_by_pattern, root .. '/' .. path), not path:find 'old')
  end
  for _, narrow in ipairs { false, true } do
    for _, grep in ipairs { false, true } do
      local expected = vim.deepcopy(visible)
      if not narrow then table.insert(expected, 'ignored.py') end
      if not grep then table.insert(expected, '.gitignore') end
      local lhs = grep and (narrow and ' sG' or ' sg') or (narrow and ' fF' or ' ff')
      keys(lhs)
      local buf = api.nvim_get_current_buf()
      check('picker ' .. lhs, vim.bo.filetype, 'TelescopePrompt')
      local picker = require('telescope.actions.state').get_current_picker(buf)
      if grep then picker:set_prompt 'old_1' end
      vim.wait(3000, function() return picker.manager and picker.manager:num_results() >= #expected end)
      local files = {}
      for entry in picker.manager:iter() do
        table.insert(files, ((entry.filename or entry.value):gsub('^%./', ''):gsub('^' .. vim.pesc(fn.getcwd()) .. '/', '')))
      end
      require('telescope.actions').close(buf)
      table.sort(files)
      table.sort(expected)
      check(lhs, files, expected)
    end
  end

  local grug = require 'grug-far'
  keys ' sR'
  local live = grug.get_instance(api.nvim_get_current_buf())
  local ready = false
  live:when_ready(function() ready = true end)
  assert(vim.wait(3000, function() return ready end))
  check('open via mapping', live:is_open(), true)
  check('sync all shortcut', fn.maparg(' s', 'n', false, true).desc, 'Sync All')
  keys ' c'
  check('closed', fn.bufname() == '', true)
  local function preview(filters)
    local inst = grug.open {
      startInInsertMode = false,
      history = { autoSave = { enabled = false } },
      prefills = { search = 'old_([0-9])', replacement = 'new_$1', flags = filters and '' or '-tpy', filesFilter = filters or '' },
    }
    assert(vim.wait(4000, function() return inst:get_status_info().status == 'success' end))
    return inst
  end
  local inst = preview '*.py'
  check('explicit glob includes ignored.py', inst:get_status_info().stats.files, 5)
  inst:close()
  inst = preview()
  check('regex + file type', inst:get_status_info().stats.files, 4)
  check('preview', fn.search '^new_1$' > 0, true)
  local before = api.nvim_buf_get_lines(0, 0, -1, false)
  keys '"_2dd'
  keys 'u'
  check('undo preview edit', api.nvim_buf_get_lines(0, 0, -1, false), before)
  keys ' c'
  check('cancel preview', fn.readfile 'main.py', input)
  inst = preview()
  assert(fn.search '^main[.]py$' > 0 and fn.search '^new_1$' > 0)
  keys ' l'
  assert(vim.wait(3000, function() return fn.readfile('main.py')[1] == 'new_1' end))
  check('sync one line', fn.readfile 'main.py', { 'new_1', 'old_2' })
  check('other file', fn.readfile '.hidden.py', input)
  assert(vim.wait(3000, function() return inst:get_status_info().status == 'success' end))
  inst:close()
  inst = preview()
  assert(fn.search '^main[.]py$' > 0 and fn.search '^old_2$' > 0)
  keys '"_2dd'
  keys ' s'
  assert(vim.wait(4000, function() return inst:get_status_info().status == 'success' and fn.readfile('.hidden.py')[2] == 'new_2' end))
  check('excluded diff remains unchanged', fn.readfile 'main.py', { 'new_1', 'old_2' })
  inst:close()
  for _, path in ipairs(visible) do
    fn.writefile(input, path)
  end
  inst = preview()
  keys ' r'
  assert(vim.wait(4000, function() return inst:get_status_info().status == 'success' and fn.readfile('main.py')[2] == 'new_2' end))
  for _, path in ipairs(visible) do
    check('bulk ' .. path, fn.readfile(path), path:match '%.py$' and { 'new_1', 'new_2' } or input)
  end
  check('ignored', fn.readfile 'ignored.py', input)
  for _, path in ipairs(excluded) do
    check('no writes ' .. path, fn.readfile(path), input)
  end
  inst:close()
  check('no Neovim errors', vim.v.errmsg, '')
end

local ok, err = xpcall(run, debug.traceback)
vim.cmd.cd(cwd)
fn.delete(root, 'rf')
if not ok then print(err) end
print('search: ' .. passed .. ' passed')
vim.cmd(ok and 'qa!' or 'cquit!')
