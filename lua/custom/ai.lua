local daemon = require 'cursortab.daemon'
local M = { url = 'http://127.0.0.1:18081' }
local last, busy, health

-- Probe only the local server. Never include a filename or buffer content.
function M.refresh(force)
  if busy or #vim.api.nvim_list_uis() == 0 or not daemon.is_enabled() then return end
  if not force and last and vim.uv.now() - last < 15000 then return end
  busy, last = true, vim.uv.now()
  vim.system(
    { 'curl', '-q', '--noproxy', '*', '-s', '-o', '/dev/null', '-w', '%{http_code}', '--max-time', '2', M.url .. '/health' },
    {},
    vim.schedule_wrap(function(res)
      busy = false
      if res.code == 7 or res.stdout == '503' then
        health = 'Sweep down'
      elseif res.code == 0 and res.stdout == '200' then
        health = 'AI'
      else
        health = 'Sweep?'
      end
      vim.cmd.redrawstatus()
    end)
  )
end

function M.label()
  if not daemon.is_enabled() then return 'AI off' end
  local channel = daemon.get_channel_status().channel_id
  if not channel or channel <= 0 or not vim.api.nvim_get_chan_info(channel).id then return 'AI daemon?' end
  return health or 'Sweep?'
end

vim.api.nvim_create_autocmd({ 'UIEnter', 'FocusGained', 'InsertEnter' }, { callback = function() M.refresh(false) end })
vim.keymap.set('n', '<leader>ua', function()
  require('cursortab').toggle()
  M.refresh(true)
  vim.cmd.redrawstatus()
end, { desc = 'Toggle CursorTab' })
return M
