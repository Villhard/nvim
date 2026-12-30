vim.pack.add { 'https://github.com/nvim-mini/mini.nvim' }

local miniclue = require 'mini.clue'
miniclue.setup {
  window = {
    delay = 300,
    config = { width = 'auto' },
  },
  triggers = {
    { mode = 'n', keys = '<Leader>' },
    { mode = 'x', keys = '<Leader>' },
    { mode = 'n', keys = 'g' },
    { mode = 'x', keys = 'g' },
    { mode = 'n', keys = '[' },
    { mode = 'n', keys = ']' },
    { mode = 'n', keys = "'" },
    { mode = 'n', keys = '`' },
    { mode = 'x', keys = "'" },
    { mode = 'x', keys = '`' },
    { mode = 'n', keys = '"' },
    { mode = 'x', keys = '"' },
    { mode = 'i', keys = '<C-r>' },
    { mode = 'c', keys = '<C-r>' },
    { mode = 'n', keys = 'z' },
    { mode = 'x', keys = 'z' },
    { mode = 'n', keys = '<C-w>' },
  },
  clues = {
    { mode = 'n', keys = '<Leader>b', desc = '+Buffer' },
    { mode = 'n', keys = '<Leader>c', desc = '+Code' },
    { mode = 'x', keys = '<Leader>c', desc = '+Code' },
    { mode = 'n', keys = '<Leader>d', desc = '+Debug' },
    { mode = 'n', keys = '<Leader>f', desc = '+Find/File' },
    { mode = 'n', keys = '<Leader>g', desc = '+Git' },
    { mode = 'n', keys = '<Leader>gh', desc = '+Hunks' },
    { mode = 'x', keys = '<Leader>gh', desc = '+Hunks' },
    { mode = 'n', keys = '<Leader>s', desc = '+Search' },
    { mode = 'x', keys = '<Leader>s', desc = '+Search' },
    { mode = 'n', keys = '<Leader>t', desc = '+Test' },
    { mode = 'n', keys = '<Leader>u', desc = '+UI/Toggle' },
    { mode = 'n', keys = '<Leader>w', desc = '+Window' },
    { mode = 'n', keys = '<Leader>wh', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>wj', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>wk', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>wl', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>ww', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>wx', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>wr', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>w,', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>w.', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>w-', postkeys = '<Leader>w' },
    { mode = 'n', keys = '<Leader>w=', postkeys = '<Leader>w' },
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },
}

if vim.g.have_nerd_font then
  require('mini.icons').setup()
  MiniIcons.mock_nvim_web_devicons()
end

require('mini.ai').setup {
  custom_textobjects = require('custom.structure').objects,
  mappings = {
    around_next = 'aa',
    inside_next = 'ii',
  },
  n_lines = 500,
}

require('mini.surround').setup()

local statusline = require 'mini.statusline'
statusline.setup { use_icons = vim.g.have_nerd_font }

---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function() return require('custom.ai').label() .. ' %2l:%-2v' end
