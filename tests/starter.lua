-- Wait for VimEnter and MiniStarterOpened, just like an interactive launch.
local api = vim.api
local passed = 0
local function check(label, condition)
  assert(condition, label)
  passed = passed + 1
end

local function keys(seq) api.nvim_feedkeys(vim.keycode(seq), 'x', false) end
local function is_starter() return vim.bo.filetype == 'ministarter' end
local function run()
  check('empty launch', is_starter())
  for key in ('fnrgecq'):gmatch '.' do
    check('local key ' .. key, vim.fn.maparg(key, 'n', false, true).buffer == 1)
  end

  check('seven menu entries', #require('mini.starter').content_to_items() == 7)
  check('no cheatsheet mapping', vim.fn.maparg('h', 'n', false, true).buffer ~= 1)

  for _, dims in ipairs { { 100, 48, 28 }, { 70, 35, 21 }, { 50, 29, 16 }, { 36, 24, 12 }, { 30, 20, 9 }, { 22, 12, 0 } } do
    vim.o.columns, vim.o.lines = dims[1], dims[2]
    api.nvim_exec_autocmds('VimResized', {})
    local lines = api.nvim_buf_get_lines(0, 0, -1, false)
    local height = 0
    for _, row in ipairs(require('mini.starter').get_content()) do
      for _, unit in ipairs(row) do
        if unit.type == 'header' then height = height + 1 end
      end
    end
    check('portrait height ' .. dims[3], height == dims[3])
    check('menu visible', #lines <= vim.fn.winheight(0) and lines[#lines]:match 'Quit +q$')
    check('fits width', vim.iter(lines):all(function(line) return vim.fn.strdisplaywidth(line) <= vim.fn.winwidth(0) end))
  end

  vim.o.columns, vim.o.lines = 100, 40
  keys 'n'
  check('new file', vim.bo.buftype == '' and vim.bo.modifiable and vim.fn.bufname() == '')
  check('normal window restored', vim.wo.statusline ~= ' ' and vim.fn.maparg('h', 'n', false, true).buffer ~= 1)
  vim.cmd.bdelete()
  check('delete unnamed buffer', vim.wait(500, is_starter))
  vim.cmd.edit 'README.md'
  vim.cmd.edit 'KEYMAPS.md'
  keys '<Space>bd'
  vim.wait(20)
  check('other file stays open', vim.fn.expand '%:t' == 'README.md')
  keys '<Space>bd'
  check('delete last file', vim.wait(500, is_starter))
  local cwd = vim.fn.getcwd()
  keys 'e'
  vim.wait(500, function() return vim.bo.filetype == 'neo-tree' end)
  check('explorer without cwd prompt', vim.bo.filetype == 'neo-tree' and vim.fn.getcwd() == cwd)
  check('no errors', vim.v.errmsg == '')
end

api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = vim.schedule_wrap(function()
    local ok, err = xpcall(run, debug.traceback)
    if not ok then
      print(err)
      return vim.cmd 'cquit!'
    end
    print(('starter: %d passed'):format(passed))
    vim.cmd 'qa!'
  end),
})
