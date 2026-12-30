-- Keep path components literal. Only Neo-tree additionally hides Windows thumbnails.
local excluded = {
  '.DS_Store',
  '.git',
  '.mypy_cache',
  '.pytest_cache',
  '.ruff_cache',
  '.venv',
  '.vscode',
  '__pycache__',
  'node_modules',
  'venv',
  'docs/nxs/briefs/archive',
  'docs/nxs/plans/completed',
}
local M = { patterns = {}, names = { 'thumbs.db' }, paths = {} }
for _, path in ipairs(excluded) do
  if path:find '/' then
    table.insert(M.paths, '*/' .. path)
  else
    table.insert(M.names, path)
  end
  local literal = vim.pesc(path)
  for _, prefix in ipairs { '^', '/' } do
    table.insert(M.patterns, prefix .. literal .. '/')
    table.insert(M.patterns, prefix .. literal .. '$')
  end
end

-- Telescope appends arguments to these lists, so build a fresh one per picker.
function M.files(respect_ignore)
  local cmd = { 'fd', '--type', 'f', '--hidden' }
  if not respect_ignore then table.insert(cmd, '--no-ignore') end
  for _, path in ipairs(excluded) do
    vim.list_extend(cmd, { '--exclude', '**/' .. path })
  end
  return cmd
end

function M.grep(respect_ignore)
  local args = { '--hidden' }
  if not respect_ignore then table.insert(args, '--no-ignore') end
  for _, path in ipairs(excluded) do
    table.insert(args, '--glob=!**/' .. path)
  end
  return args
end

return M
