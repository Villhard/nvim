#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for suite in editor search; do
  nvim --headless -n -i NONE --cmd 'lua vim.lsp.enable = function() end' "+luafile tests/$suite.lua" +cquit
  echo
done
nvim --headless -n -i NONE --cmd 'lua vim.lsp.enable = function() end' "+luafile tests/starter.lua"
echo
project=$(mktemp -d)
trap 'rm -rf "$project"' EXIT
printf '[tool.ruff]\n' > "$project/pyproject.toml"
printf 'def example(value: int) -> int:\n    return value\n\nanswer = example(42)\n' > "$project/demo.py"
nvim --headless -n -i NONE "$project/demo.py" +'luafile tests/lsp.lua' +cquit
