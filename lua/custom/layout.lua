-- Automatic macOS keyboard layout switching via `im-select`, plus `langmap` as a safety net
-- for keys typed in the ~40ms async window right after leaving Insert/Cmdline/Terminal mode.

local EN = 'com.apple.keylayout.ABC'
local IM = 'im-select'

-- Single-key Russian (ЙЦУКЕН) fallback for Normal/Visual/Operator-pending modes.
vim.opt.langmap = 'ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,'
  .. 'фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz,'
  .. [[ю.ё`х[ъ]э'Ж:Б<Ю>Э"Х{Ъ}Ё~]]

if vim.fn.executable(IM) ~= 1 then
  vim.schedule(function()
    vim.notify('layout: `' .. IM .. '` not found in PATH; automatic layout switching disabled', vim.log.levels.WARN)
  end)
  return
end

local saved_insert_layout = nil
local focused = true
local warned_error = false

local function warn_once(res)
  if warned_error then return end
  warned_error = true
  vim.schedule(function()
    vim.notify(
      string.format('layout: `%s` exited with code %d: %s', IM, res.code, vim.trim(res.stderr or '')),
      vim.log.levels.WARN
    )
  end)
end

local function switch_to(layout)
  vim.system({ IM, layout }, { text = true }, function(res)
    if res.code ~= 0 then warn_once(res) end
  end)
end

local function to_en(save_for_insert)
  if not focused then return end
  vim.system({ IM }, { text = true }, function(res)
    if res.code ~= 0 then
      warn_once(res)
      return
    end
    local current = vim.trim(res.stdout or '')
    if save_for_insert then saved_insert_layout = current end
    if current ~= '' and current ~= EN then switch_to(EN) end
  end)
end

local group = vim.api.nvim_create_augroup('custom-layout', { clear = true })

vim.api.nvim_create_autocmd('InsertLeave', {
  group = group,
  callback = function() to_en(true) end,
})

vim.api.nvim_create_autocmd({ 'CmdlineLeave', 'TermLeave' }, {
  group = group,
  callback = function() to_en(false) end,
})

vim.api.nvim_create_autocmd('InsertEnter', {
  group = group,
  callback = function()
    if focused and saved_insert_layout and saved_insert_layout ~= '' and saved_insert_layout ~= EN then
      switch_to(saved_insert_layout)
    end
  end,
})

vim.api.nvim_create_autocmd('FocusLost', {
  group = group,
  callback = function() focused = false end,
})

vim.api.nvim_create_autocmd('FocusGained', {
  group = group,
  callback = function()
    focused = true
    if vim.fn.mode() == 'n' then to_en(false) end
  end,
})
