-- Neovim config — lightweight terminal editor.
-- Keeps: monochrome theme (colors/mono.lua), treesitter highlighting, telescope fuzzy find.
-- Intentionally NOT an IDE: no LSP, completion, formatters, snippets, lint, or debug.

-- ============================================================
-- SECTION 1: FOUNDATION
-- Leader, options, keymaps, autocommands
-- ============================================================
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key (must happen before plugins load)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font selected in the terminal
  vim.g.have_nerd_font = false

  -- [[ Options ]] -- see `:help vim.o`
  vim.o.number = true
  vim.o.mouse = 'a'
  vim.o.showmode = false -- mode already shown in the status line
  -- Sync clipboard with the OS (scheduled to not slow startup)
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)
  vim.o.breakindent = true
  vim.o.undofile = true
  vim.o.swapfile = false
  vim.o.ignorecase = true
  vim.o.smartcase = true
  vim.o.signcolumn = 'yes'
  vim.o.updatetime = 250
  vim.o.timeoutlen = 300
  vim.o.splitright = true
  vim.o.splitbelow = true
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
  vim.o.inccommand = 'split' -- live preview of :substitute
  vim.o.cursorline = true
  vim.o.scrolloff = 10
  vim.o.confirm = true -- ask to save instead of failing on :q with unsaved changes

  -- Folds come from treesitter; open everything by default
  vim.o.foldmethod = 'expr'
  vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  vim.o.foldlevel = 99

  -- Make Vim motions work on the Russian (ЙЦУКЕН) keyboard layout.
  -- In Normal/Visual/Operator-pending modes a Russian letter maps to the
  -- command on the same physical key (й->q, ф->a, ...). Insert mode is unaffected.
  --   See `:help 'langmap'`
  vim.opt.langmap =
    'ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,'
    .. 'фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz,'
    -- Punctuation, all of it except lowercase ',' and ';' — those are langmap's
    -- own separators and would need escaping. The rest maps cleanly:
    --   ю->.(repeat change)  ё->`  х->[  ъ->]  э->'
    --   Ж->: (cmdline)  Б-><  Ю->> (visual indent)  Э->"  Х->{  Ъ->}  Ё->~
    .. [[ю.ё`х[ъ]э'Ж:Б<Ю>Э"Х{Ъ}Ё~]]

  -- [[ Keymaps ]] -- see `:help vim.keymap.set()`
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>') -- clear search highlight
  vim.keymap.set('n', '<leader>w', '<cmd>write<CR>', { desc = '[W]rite file' })
  vim.keymap.set('n', '<leader>bd', '<cmd>bdelete<CR>', { desc = '[B]uffer [D]elete' })

  -- Folds - same keys as in the IDE vim configs
  vim.keymap.set('n', '<leader><leader>', 'za', { desc = 'Toggle fold under cursor' })
  vim.keymap.set('n', '<leader>c', 'zM', { desc = '[C]lose all folds' })
  vim.keymap.set('n', '<leader>o', 'zR', { desc = '[O]pen all folds' })
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- Move focus between splits with CTRL+<hjkl>
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  -- [[ Autocommands ]] -- see `:help lua-guide-autocommands`
  -- Briefly highlight yanked text
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
    callback = function() vim.hl.on_yank() end,
  })
end

-- Helper: build a GitHub URL from `owner/repo`.
---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

-- ============================================================
-- SECTION 2: PLUGIN MANAGER (vim.pack)
-- Build hooks for plugins that need compilation. See `:help vim.pack`.
-- ============================================================
do
  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local output = (result.stderr ~= '' and result.stderr) or result.stdout or ''
      if output == '' then output = 'No output from build command.' end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
        run_build(name, { 'make' }, ev.data.path)
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

-- ============================================================
-- SECTION 3: COLORSCHEME
-- mono (colors/mono.lua, based on ilyasyoy-mono), light/dark auto-synced with macOS appearance.
-- ============================================================
do
  local function detect_background()
    if vim.fn.has 'mac' == 1 then
      local ok, apple_interface_style = pcall(vim.fn.system, { 'defaults', 'read', '-g', 'AppleInterfaceStyle' })
      if ok and apple_interface_style:match 'Dark' then return 'dark' end
    end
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
end

-- ============================================================
-- SECTION 4: FUZZY FINDER (Telescope)
-- File / grep / buffer search with project-specific ignore lists.
-- ============================================================
do
  ---@type (string|vim.pack.Spec)[]
  local telescope_plugins = {
    gh 'nvim-lua/plenary.nvim',
    gh 'nvim-telescope/telescope.nvim',
    gh 'nvim-telescope/telescope-ui-select.nvim',
  }
  if vim.fn.executable 'make' == 1 then table.insert(telescope_plugins, gh 'nvim-telescope/telescope-fzf-native.nvim') end
  vim.pack.add(telescope_plugins)

  -- Paths hidden from pickers. Three forms because each tool filters differently:
  --   search_ignore_patterns — Lua patterns for telescope's file_ignore_patterns
  --   find_files_command      — fd --exclude args for `<leader>sf`
  --   rg_search_args          — ripgrep --glob args for grep pickers
  local search_ignore_patterns = {
    '%.DS_Store$',
    '%.git/',
    '%.claude/projects/',
    'docs/nxs/briefs/archive/',
    'docs/nxs/plans/completed/',
    '%.mypy_cache/',
    '%.pytest_cache/',
    '%.ruff_cache/',
    '%.venv/',
    '%.vscode/',
    '__pycache__/',
    'node_modules/',
    'venv/',
  }

  local find_files_command = {
    'fd', '--type', 'f', '--hidden', '--no-ignore',
    '--exclude', '.DS_Store',
    '--exclude', '.git',
    '--exclude', '.claude/projects',
    '--exclude', 'docs/nxs/briefs/archive',
    '--exclude', 'docs/nxs/plans/completed',
    '--exclude', '.mypy_cache',
    '--exclude', '.pytest_cache',
    '--exclude', '.ruff_cache',
    '--exclude', '.venv',
    '--exclude', '.vscode',
    '--exclude', '__pycache__',
    '--exclude', 'node_modules',
    '--exclude', 'venv',
  }

  local rg_search_args = {
    '--hidden', '--no-ignore',
    '--glob', '!**/.DS_Store',
    '--glob', '!**/.git/**',
    '--glob', '!**/.claude/projects/**',
    '--glob', '!**/docs/nxs/briefs/archive/**',
    '--glob', '!**/docs/nxs/plans/completed/**',
    '--glob', '!**/.mypy_cache/**',
    '--glob', '!**/.pytest_cache/**',
    '--glob', '!**/.ruff_cache/**',
    '--glob', '!**/.venv/**',
    '--glob', '!**/.vscode/**',
    '--glob', '!**/__pycache__/**',
    '--glob', '!**/node_modules/**',
    '--glob', '!**/venv/**',
  }

  require('telescope').setup {
    defaults = {
      file_ignore_patterns = search_ignore_patterns,
    },
    extensions = {
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }
  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')

  local builtin = require 'telescope.builtin'
  vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
  vim.keymap.set('n', '<leader>sf', function() builtin.find_files { find_command = find_files_command } end, { desc = '[S]earch [F]iles' })
  vim.keymap.set('n', '<leader>gs', builtin.git_status, { desc = '[G]it [S]tatus' })
  vim.keymap.set({ 'n', 'v' }, '<leader>sw', function()
    builtin.grep_string { additional_args = function() return rg_search_args end }
  end, { desc = '[S]earch current [W]ord' })
  vim.keymap.set('n', '<leader>sg', function()
    builtin.live_grep { additional_args = function() return rg_search_args end }
  end, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
  vim.keymap.set('n', '<leader>sb', builtin.buffers, { desc = '[S]earch [B]uffers' })
  vim.keymap.set('n', '<leader>/', function()
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 10,
      previewer = false,
    })
  end, { desc = '[/] Fuzzily search in current buffer' })
  vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = '[S]earch [N]eovim files' })
end

-- ============================================================
-- SECTION 5: TREESITTER (highlighting + indentation)
-- See `:help nvim-treesitter-intro`.
-- ============================================================
do
  vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

  local parsers = {
    'bash',
    'c',
    'diff',
    'go',
    'gomod',
    'gosum',
    'gowork',
    'html',
    'javascript',
    'json',
    'lua',
    'luadoc',
    'markdown',
    'markdown_inline',
    'python',
    'query',
    'tsx',
    'typescript',
    'vim',
    'vimdoc',
  }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    if not vim.treesitter.language.add(language) then return end
    vim.treesitter.start(buf, language)
    -- Use treesitter indentation when the language ships an indents query
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil
    if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
