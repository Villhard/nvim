local api = vim.api
local starter = require 'mini.starter'
local group = api.nvim_create_augroup('custom-starter', { clear = true })

local menu = {
  { 'f', '', 'Find file', 'Telescope find_files' },
  { 'n', '', 'New file', 'enew' },
  { 'r', '', 'Recent files', 'Telescope oldfiles' },
  { 'g', '', 'Find text', 'Telescope live_grep' },
  { 'e', '', 'File explorer', function() require('neo-tree.command').execute { toggle = true, reveal = false } end },
  { 'c', '', 'Config', function() require('telescope.builtin').find_files { cwd = vim.fn.stdpath 'config', follow = true } end },
  { 'q', '', 'Quit', 'quit' },
}

local function items()
  local width = math.min(32, api.nvim_win_get_width(0))
  local result = {}
  for _, entry in ipairs(menu) do
    local key, icon, label, action = unpack(entry)
    local text = width >= 18 and icon .. '  ' .. label or label
    if width < 15 then text = label:sub(1, math.max(0, width - 2)) end
    local name = text .. string.rep(' ', math.max(1, width - vim.fn.strdisplaywidth(text) - 1)) .. key
    table.insert(result, { name = name, action = action, section = '' })
  end
  return result
end

local function layout(content, buf)
  table.remove(content, 1) -- Empty section title
  local win = vim.fn.bufwinid(buf)
  local width, height = api.nvim_win_get_width(win), api.nvim_win_get_height(win)
  local menu_width = vim.fn.strdisplaywidth(content[1][1].string)
  local rows = {}
  for _, portrait in ipairs(require 'custom.frieren') do
    local size = 0
    for _, line in ipairs(portrait) do
      size = math.max(size, vim.fn.strdisplaywidth(line))
    end
    if size <= width and #portrait + 1 + #content <= height then
      local pad = string.rep(' ', math.floor((width - size) / 2))
      for _, line in ipairs(portrait) do
        table.insert(rows, { { type = 'header', string = pad .. line, hl = 'Normal' } })
      end
      table.insert(rows, { { type = 'empty', string = '' } })
      break
    end
  end
  local left = math.max(0, math.floor((width - menu_width) / 2))
  local spaced = height >= #rows + 2 * #content - 1
  for i, line in ipairs(starter.gen_hook.padding(left, 0)(content)) do
    if spaced and i > 1 then table.insert(rows, { { type = 'empty', string = '' } }) end
    table.insert(rows, line)
  end
  return starter.gen_hook.padding(0, math.max(0, math.floor((height - #rows) / 2)))(rows)
end

starter.setup { silent = true, items = { items }, header = '', footer = '', query_updaters = '', content_hooks = { layout } }

api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'MiniStarterOpened',
  callback = function()
    if vim.bo.filetype ~= 'ministarter' then return end
    vim.wo.scrolloff = 0
    vim.wo.statusline = ' '
    vim.opt_local.fillchars:append { eob = ' ' }
    for _, entry in ipairs(menu) do
      local action = entry[4]
      local rhs = type(action) == 'string' and '<Cmd>' .. action .. '<CR>' or action
      vim.keymap.set('n', entry[1], rhs, { buffer = true, nowait = true, desc = entry[3] })
    end
  end,
})

-- Neo-tree resizes the editor without resizing the terminal.
api.nvim_create_autocmd('WinResized', {
  group = group,
  callback = function()
    for _, win in ipairs(vim.v.event.windows) do
      if api.nvim_win_is_valid(win) and vim.bo[api.nvim_win_get_buf(win)].filetype == 'ministarter' then
        api.nvim_win_call(win, function() starter.refresh() end)
      end
    end
  end,
})

-- Both :bdelete and mini.bufremove leave an unnamed replacement after the last file.
api.nvim_create_autocmd('BufDelete', {
  group = group,
  callback = function(ev)
    if vim.v.vim_did_enter == 0 or vim.bo[ev.buf].buftype ~= '' then return end
    local buf = api.nvim_get_current_buf()
    if api.nvim_buf_get_name(buf) ~= '' then return end
    vim.schedule(function()
      if vim.v.exiting ~= vim.NIL or api.nvim_get_current_buf() ~= buf then return end
      if not vim.bo.buflisted or vim.bo.buftype ~= '' or vim.bo.filetype ~= '' or vim.bo.modified or api.nvim_buf_get_name(buf) ~= '' then return end
      if #vim.fn.getbufinfo { buflisted = 1 } ~= 1 or vim.fn.line '$' ~= 1 or vim.fn.getline(1) ~= '' then return end
      starter.open(buf)
    end)
  end,
})
