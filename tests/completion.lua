return function(check, buffer, keys)
  local ls = require 'luasnip'
  for ft, count in pairs { python = 5, go = 4 } do
    local snippets = ls.get_snippets(ft)
    check(ft .. ' snippets', #snippets, count)
    for _, snippet in ipairs(snippets) do
      buffer(ft, { '' })
      ls.snip_expand(snippet)
      check('expand ' .. snippet.trigger, vim.fn.getline '.' ~= '' or vim.fn.line '$' > 1, true)
      ls.unlink_current()
      keys '<Esc>'
    end
  end
  local provider = require('blink.cmp.sources.buffer').new {}
  for _, ft in ipairs { 'markdown', 'sql', 'yaml' } do
    buffer(ft, { 'project_name', 'pro' })
    local words
    provider:get_buf_items(vim.api.nvim_get_current_buf(), false):map(function(result) words = result end)
    vim.wait(1000, function() return words ~= nil end)
    check(ft .. ' buffer', vim.tbl_contains(words, 'project_name'), true)
  end
  local config = require 'blink.cmp.config'
  check('Enter', config.keymap['<CR>'][1], 'accept')
  check('Tab', config.keymap['<Tab>'][2], 'snippet_forward')
  check('docs', config.completion.documentation.auto_show_delay_ms, 500)
  local cursortab = require 'cursortab'
  check('headless startup skips CursorTab', vim.fn.exists ':CursortabToggle', 0)
  local setup, starts = cursortab.setup, {}
  cursortab.setup = function(opts) table.insert(starts, opts) end
  for _ = 1, 2 do
    vim.api.nvim_exec_autocmds('UIEnter', { group = 'custom-cursortab' })
  end
  cursortab.setup = setup
  check('start CursorTab once for attached UIs', #starts, 1)
  check('local completion provider', starts[1].provider.type, 'sweep')
  check('private completion requests', starts[1].provider.privacy_mode, true)
  check('completion data sharing disabled', starts[1].contribute_data, false)
  local accept, hidden = cursortab.accept, false
  local tab = config.keymap['<Tab>'][1]
  local cmp = { hide = function() hidden = true end }
  cursortab.accept = function() return true end
  check('AI accepts Tab', tab(cmp), true)
  check('AI dismisses menu', hidden, true)
  cursortab.accept = function() return false end
  check('Tab continues without AI', tab(cmp), false)
  buffer('python', { '' })
  keys 'i<Tab>x<CR>y<Esc>'
  check('Tab indentation', vim.fn.indent(1), 4)
  check('Enter newline', vim.fn.line '$', 2)
  cursortab.accept = accept
  local ai = require 'custom.ai'
  keys ' ua'
  check('toggle off', ai.label(), 'AI off')
  keys ' ua'
  local daemon = require 'cursortab.daemon'
  local status = daemon.get_channel_status
  daemon.get_channel_status = function() return {} end
  check('daemon missing', ai.label(), 'AI daemon?')
  daemon.get_channel_status = status
end
