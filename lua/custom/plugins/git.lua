vim.pack.add { 'https://github.com/lewis6991/gitsigns.nvim' }
local gitsigns = require 'gitsigns'
gitsigns.setup {
  signs = {
    add = { text = '+' }, ---@diagnostic disable-line: missing-fields
    change = { text = '~' }, ---@diagnostic disable-line: missing-fields
    delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
    topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
    changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
  },
  on_attach = function(bufnr)
    vim.keymap.set('n', ']h', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gitsigns.nav_hunk('next', { foldopen = vim.wo.foldenable })
      end
    end, { desc = 'Next git hunk', buf = bufnr })

    vim.keymap.set('n', '[h', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gitsigns.nav_hunk('prev', { foldopen = vim.wo.foldenable })
      end
    end, { desc = 'Previous git hunk', buf = bufnr })

    vim.keymap.set('v', '<leader>ghs', function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'Stage hunk', buf = bufnr })
    vim.keymap.set('v', '<leader>ghr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'Reset hunk', buf = bufnr })
    vim.keymap.set('n', '<leader>ghs', gitsigns.stage_hunk, { desc = 'Stage hunk', buf = bufnr })
    vim.keymap.set('n', '<leader>ghr', gitsigns.reset_hunk, { desc = 'Reset hunk', buf = bufnr })
    vim.keymap.set('n', '<leader>ghS', gitsigns.stage_buffer, { desc = 'Stage buffer', buf = bufnr })
    vim.keymap.set('n', '<leader>ghR', gitsigns.reset_buffer, { desc = 'Reset buffer', buf = bufnr })
    vim.keymap.set('n', '<leader>ghp', gitsigns.preview_hunk, { desc = 'Preview hunk', buf = bufnr })
    vim.keymap.set('n', '<leader>ghi', gitsigns.preview_hunk_inline, { desc = 'Preview hunk inline', buf = bufnr })
    vim.keymap.set('n', '<leader>ghb', function() gitsigns.blame_line { full = true } end, { desc = 'Blame line', buf = bufnr })
    vim.keymap.set('n', '<leader>ghd', gitsigns.diffthis, { desc = 'Diff against index', buf = bufnr })
    vim.keymap.set('n', '<leader>ghD', function() gitsigns.diffthis '~' end, { desc = 'Diff against last commit', buf = bufnr })
    vim.keymap.set('n', '<leader>ghf', function() gitsigns.setqflist 'all' end, { desc = 'Hunks quickfix (repo)', buf = bufnr })
    vim.keymap.set('n', '<leader>ghq', gitsigns.setqflist, { desc = 'Hunks quickfix (file)', buf = bufnr })
    vim.keymap.set('n', '<leader>ub', gitsigns.toggle_current_line_blame, { desc = 'Toggle git blame line', buf = bufnr })
    vim.keymap.set('n', '<leader>ud', gitsigns.toggle_word_diff, { desc = 'Toggle git word diff', buf = bufnr })
    vim.keymap.set({ 'o', 'x' }, 'ih', gitsigns.select_hunk, { desc = 'Inside git hunk', buf = bufnr })
  end,
}
