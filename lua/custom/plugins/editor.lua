vim.o.title = true

-- Long lines do not wrap by default; <leader>uw toggles wrapping in the current window.
vim.o.wrap = false
vim.o.colorcolumn = '120'
vim.keymap.set('n', '<leader>uw', '<cmd>setlocal wrap!<CR>', { desc = 'Toggle line wrap' })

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

-- When opening a line after "- name: value", native YAML only aligns the
-- next key once its colon is typed. Keep that alignment while typing it.
local M = {}
function M.yaml_indent()
  local line = vim.v.lnum
  local prev = vim.fn.prevnonblank(line - 1)
  if prev > 0 and vim.fn.getline(line):match '^%s*$' and vim.fn.getline(prev):match '^%s*%- [^:]+:%s+%S' then return vim.fn.indent(prev) + 2 end
  return vim.fn.GetYAMLIndent(line)
end
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'yaml',
  callback = function(args) vim.bo[args.buf].indentexpr = "v:lua.require'custom.plugins.editor'.yaml_indent()" end,
})

-- Keep all text visible; no folding providers or mappings.
vim.o.foldenable = false

-- Buffer management (LazyVim convention; built-in `[b` / `]b` cycle listed buffers).
vim.keymap.set('n', '<leader>bd', function() require('mini.bufremove').delete(0, false) end, { desc = 'Delete buffer' })

-- Window management under `<leader>w` (repeatable submode configured in mini.clue).
vim.keymap.set('n', '<leader>wv', '<cmd>vsplit<CR>', { desc = 'Split right' })
vim.keymap.set('n', '<leader>ws', '<cmd>split<CR>', { desc = 'Split below' })
vim.keymap.set('n', '<leader>wd', '<cmd>close<CR>', { desc = 'Close window' })
vim.keymap.set('n', '<leader>wq', '<cmd>close<CR>', { desc = 'Close window' })
vim.keymap.set('n', '<leader>wo', '<cmd>only<CR>', { desc = 'Only this window' })
vim.keymap.set('n', '<leader>we', '<cmd>wincmd =<CR>', { desc = 'Equalize window sizes' })
vim.keymap.set('n', '<leader>wh', '<cmd>wincmd h<CR>', { desc = 'Focus left' })
vim.keymap.set('n', '<leader>wj', '<cmd>wincmd j<CR>', { desc = 'Focus down' })
vim.keymap.set('n', '<leader>wk', '<cmd>wincmd k<CR>', { desc = 'Focus up' })
vim.keymap.set('n', '<leader>wl', '<cmd>wincmd l<CR>', { desc = 'Focus right' })
vim.keymap.set('n', '<leader>ww', '<cmd>wincmd p<CR>', { desc = 'Previous window' })
vim.keymap.set('n', '<leader>wx', '<cmd>wincmd x<CR>', { desc = 'Swap window' })
vim.keymap.set('n', '<leader>wr', '<cmd>wincmd r<CR>', { desc = 'Rotate windows' })
vim.keymap.set('n', '<leader>w,', '<cmd>vertical resize -5<CR>', { desc = 'Narrower' })
vim.keymap.set('n', '<leader>w.', '<cmd>vertical resize +5<CR>', { desc = 'Wider' })
vim.keymap.set('n', '<leader>w-', '<cmd>resize -3<CR>', { desc = 'Shorter' })
vim.keymap.set('n', '<leader>w=', '<cmd>resize +3<CR>', { desc = 'Taller' })

local terminal
vim.keymap.set('n', '<leader>ft', function()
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
    vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { buffer = terminal, desc = 'Exit terminal mode' })
    vim.api.nvim_create_autocmd('TermClose', {
      buffer = terminal,
      once = true,
      callback = function() terminal = nil end,
    })
  end
  vim.cmd.startinsert()
end, { desc = 'Toggle terminal' })

return M
