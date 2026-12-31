vim.pack.add { { src = 'https://github.com/L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
require('luasnip').setup {}

require 'custom.snippets'

vim.pack.add { 'https://github.com/cursortab/cursortab.nvim' }
local ai = require 'custom.ai'
local cursor_options = {
  provider = {
    type = 'sweep',
    url = ai.url,
    completion_path = '/v1/completions',
    model = 'sweep-next-edit',
    max_tokens = 256,
    privacy_mode = true,
  },
  contribute_data = false,
  keymaps = { accept = false, partial_accept = false },
  blink = { enabled = false },
  behavior = { enabled_modes = { 'insert' } },
}

-- A headless command can exit while CursorTab is still spawning its daemon.
vim.api.nvim_create_autocmd('UIEnter', {
  group = vim.api.nvim_create_augroup('custom-cursortab', { clear = true }),
  once = true,
  callback = function() require('cursortab').setup(cursor_options) end,
})

vim.pack.add { { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' } }

require('blink.cmp').setup {
  keymap = {
    preset = 'enter',
    -- Enter accepts ordinary completion; Tab tries AI, then snippet navigation, then literal input.
    ['<CR>'] = { 'accept', 'fallback' },
    ['<Tab>'] = {
      function(cmp)
        local accepted = require('cursortab').accept()
        if accepted then cmp.hide() end
        return accepted
      end,
      'snippet_forward',
      'fallback',
    },
  },

  appearance = {
    nerd_font_variant = 'mono',
  },

  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 500 },
  },

  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
    providers = { lsp = { fallbacks = {} }, path = { fallbacks = {} }, buffer = { score_offset = -5, min_keyword_length = 3 } },
  },

  snippets = { preset = 'luasnip' },

  fuzzy = { implementation = 'lua' },

  signature = { enabled = true },
}
