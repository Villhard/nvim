vim.o.title = true

-- Long lines do not wrap by default; <leader>tl toggles wrapping in the current window.
vim.o.wrap = false
vim.o.colorcolumn = '120'
vim.keymap.set('n', '<leader>tl', '<cmd>setlocal wrap!<CR>', { desc = '[T]oggle [L]ine wrap' })

-- Indent width when guess-indent has nothing to detect (a new or flat file):
-- 4 spaces, 2 for languages whose formatters use 2, a tab shown as 4 columns.
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = -1
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'lua', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'json', 'jsonc', 'html', 'css', 'scss' },
  callback = function() vim.bo.shiftwidth = 2 end,
})

-- guess-indent runs after the ftplugins and the widths above so the detected indent of a file wins;
-- its own BufReadPost autocmd fires before FileType and would be overwritten. .editorconfig still wins.
-- A tab-indented file indents by one tab, whatever shiftwidth the filetype sets.
vim.pack.add { 'https://github.com/NMAC427/guess-indent.nvim' }
require('guess-indent').setup { auto_cmd = false, on_tab_options = { expandtab = false, shiftwidth = 0 } }
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args) require('guess-indent').set_from_buffer(args.buf, true, true) end,
})

-- Python indents with the built-in python#GetIndent, not treesitter (see init.lua):
-- one shiftwidth inside brackets and a closing bracket at the opening line, as ruff format does
vim.g.python_indent = { open_paren = 'shiftwidth()', nested_paren = 'shiftwidth()', continue = 'shiftwidth()', closed_paren_align_last_line = false }

-- Keep all text visible; no folding providers or mappings.
vim.o.foldenable = false

-- Make Vim motions work on the Russian (ЙЦУКЕН) keyboard layout.
-- In Normal/Visual/Operator-pending modes a Russian letter maps to the
-- command on the same physical key (й->q, ф->a, ...). Insert mode is unaffected.
--   See `:help 'langmap'`
vim.opt.langmap = 'ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,'
  .. 'фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz,'
  -- Punctuation, all of it except lowercase ',' and ';' — those are langmap's
  -- own separators and would need escaping. The rest maps cleanly:
  --   ю->.(repeat change)  ё->`  х->[  ъ->]  э->'
  --   Ж->: (cmdline)  Б-><  Ю->> (visual indent)  Э->"  Х->{  Ъ->}  Ё->~
  .. [[ю.ё`х[ъ]э'Ж:Б<Ю>Э"Х{Ъ}Ё~]]

vim.keymap.set('n', '<leader><leader>', '<cmd>write<CR>', { desc = 'Write file' })
vim.keymap.set('n', '<leader><BS>', function() require('mini.bufremove').delete(0, false) end, { desc = 'Close buffer' })
vim.keymap.set('n', '[b', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
vim.keymap.set('n', ']b', '<cmd>bnext<CR>', { desc = 'Next buffer' })

vim.keymap.set('n', '<leader>wv', '<cmd>vsplit<CR>', { desc = '[W]indow [V]ertical split' })
vim.keymap.set('n', '<leader>ws', '<cmd>split<CR>', { desc = '[W]indow horizontal [S]plit' })
vim.keymap.set('n', '<leader>wq', '<cmd>close<CR>', { desc = '[W]indow close' })
vim.keymap.set('n', '<leader>wo', '<cmd>only<CR>', { desc = '[W]indow [O]nly' })
vim.keymap.set('n', '<leader>w=', '<cmd>wincmd =<CR>', { desc = '[W]indow equalize sizes' })
vim.keymap.set('n', '<leader>wh', '<cmd>wincmd h<CR>', { desc = '[W]indow focus left' })
vim.keymap.set('n', '<leader>wj', '<cmd>wincmd j<CR>', { desc = '[W]indow focus down' })
vim.keymap.set('n', '<leader>wk', '<cmd>wincmd k<CR>', { desc = '[W]indow focus up' })
vim.keymap.set('n', '<leader>wl', '<cmd>wincmd l<CR>', { desc = '[W]indow focus right' })
vim.keymap.set('n', '<leader>ww', '<cmd>wincmd p<CR>', { desc = '[W]indow previous' })

local terminal
vim.keymap.set('n', '<leader>et', function()
  if terminal and vim.api.nvim_buf_is_valid(terminal) then
    local win = vim.fn.bufwinid(terminal)
    if win ~= -1 then
      vim.api.nvim_win_hide(win)
      return
    end
    vim.cmd 'botright 12split'
    vim.api.nvim_win_set_buf(0, terminal)
  else
    vim.cmd 'botright 12new'
    vim.cmd.terminal()
    terminal = vim.api.nvim_get_current_buf()
    vim.bo.bufhidden = 'hide'
    vim.bo.buflisted = false
    vim.api.nvim_create_autocmd('TermClose', {
      buffer = terminal,
      once = true,
      callback = function() terminal = nil end,
    })
  end
  vim.cmd.startinsert()
end, { desc = 'Toggle terminal' })
