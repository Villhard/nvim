-- mono (colors/mono.lua, generated from ~/.config/mono-theme/mono.py), light/dark auto-synced with macOS appearance.
-- Outside macOS, let Neovim detect terminal background (OSC 11) and load mono without forcing light.

if vim.fn.has 'mac' ~= 1 then
  vim.cmd.colorscheme 'mono'
  return
end

local function detect_background()
  local ok, apple_interface_style = pcall(vim.fn.system, { 'defaults', 'read', '-g', 'AppleInterfaceStyle' })
  if ok and apple_interface_style:match 'Dark' then return 'dark' end
  return 'light'
end

local function sync_background(force)
  local background = detect_background()
  if force or vim.o.background ~= background then
    vim.o.background = background
    vim.cmd.colorscheme 'mono'
  end
end

sync_background(true)

vim.api.nvim_create_user_command('SyncTheme', function() sync_background(true) end, { desc = 'Sync colorscheme background with macOS appearance' })

local theme_sync_group = vim.api.nvim_create_augroup('theme-sync', { clear = true })
vim.api.nvim_create_autocmd('FocusGained', {
  group = theme_sync_group,
  desc = 'Sync colorscheme when Neovim gains focus',
  callback = function() sync_background(false) end,
})
vim.api.nvim_create_autocmd('VimResume', {
  group = theme_sync_group,
  desc = 'Sync colorscheme when Neovim resumes',
  callback = function() sync_background(false) end,
})
