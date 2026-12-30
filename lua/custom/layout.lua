-- Automatic macOS keyboard layout switching via `im-select`, plus `langmap` as a safety net
-- for keys typed in the ~40ms async window right after leaving Insert/Cmdline/Terminal mode.

local EN = 'com.apple.keylayout.ABC'
local IM = 'im-select'

-- Single-key Russian (ЙЦУКЕН) fallback for Normal/Visual/Operator-pending modes.
vim.opt.langmap = 'ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,'
  .. 'фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz,'
  .. [[ю.ё`х[ъ]э'Ж:Б<Ю>Э"Х{Ъ}Ё~]]

local group = vim.api.nvim_create_augroup('custom-layout', { clear = true })

if vim.fn.has 'mac' ~= 1 then return end

if vim.fn.executable(IM) ~= 1 then
  vim.schedule(function() vim.notify('layout: `' .. IM .. '` not found in PATH; automatic layout switching disabled', vim.log.levels.WARN) end)
  return
end

local saved_insert_layout = nil
local focused = true
local warned_error = false

local function warn_once(res)
  if warned_error then return end
  warned_error = true
  vim.schedule(function() vim.notify(string.format('layout: `%s` exited with code %d: %s', IM, res.code, vim.trim(res.stderr or '')), vim.log.levels.WARN) end)
end

-- Ignore obsolete reads. Serialize writes so a slow switch to ABC cannot win
-- over a later request to restore the Insert layout.
local generation = 0
local writing, desired
local capture_pending = false

local function switch_to(layout)
  desired = layout
  if writing or not focused then return end
  writing = layout
  vim.system({ IM, layout }, { text = true }, function(res)
    writing = nil
    if res.code ~= 0 then warn_once(res) end
    if focused and desired and desired ~= layout then switch_to(desired) end
  end)
end

local function to_en(save_for_insert)
  if not focused then return end
  generation = generation + 1
  if writing then
    -- The keyboard is in transition. Keep the last known Insert layout.
    switch_to(EN)
    return
  end
  local request = generation
  if save_for_insert then
    saved_insert_layout = nil
    capture_pending = true
  end
  vim.system({ IM }, { text = true }, function(res)
    if request ~= generation or not focused then return end
    local capture = capture_pending
    capture_pending = false
    if res.code ~= 0 then
      warn_once(res)
      return
    end
    local current = vim.trim(res.stdout or '')
    if capture then saved_insert_layout = current end
    if current ~= '' and current ~= EN then switch_to(EN) end
  end)
end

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
    generation = generation + 1
    capture_pending = false
    if focused and saved_insert_layout and saved_insert_layout ~= '' and saved_insert_layout ~= EN then switch_to(saved_insert_layout) end
  end,
})

vim.api.nvim_create_autocmd('FocusLost', {
  group = group,
  callback = function()
    generation = generation + 1
    capture_pending = false
    focused = false
    desired = nil
  end,
})

vim.api.nvim_create_autocmd('FocusGained', {
  group = group,
  callback = function()
    focused = true
    if vim.fn.mode() == 'n' then to_en(false) end
  end,
})
