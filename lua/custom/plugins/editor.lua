vim.o.swapfile = false

-- Folds come from treesitter; open everything by default
vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldlevel = 99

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

local leader_map = require('custom.leader').leader_map

leader_map('w', '<cmd>write<CR>', '[W]rite file')
leader_map('bd', '<cmd>bdelete<CR>', '[B]uffer [D]elete')

-- Folds - same keys as in the IDE vim configs
vim.keymap.set('n', '<leader><leader>', 'za', { desc = 'Toggle fold under cursor' })
leader_map('c', 'zM', '[C]lose all folds')
leader_map('o', 'zR', '[O]pen all folds')

require('nvim-treesitter').install { 'go', 'gomod', 'gosum', 'gowork', 'javascript', 'json', 'python', 'tsx', 'typescript' }
