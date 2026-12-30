# nvim

Личная конфигурация Neovim на Lua с темой из [Villhard/mono-theme](https://github.com/Villhard/mono-theme). Подключается как внешний репозиторий в [Villhard/dotfiles](https://github.com/Villhard/dotfiles).

## Установка

```bash
git clone https://github.com/Villhard/nvim.git ~/.config/nvim
nvim
```

## Структура

- `init.lua` — базовые настройки, загрузка плагинов и точка входа
- `lua/custom/plugins/` — модульные конфиги плагинов (`editor`, `telescope`, `neo-tree`, `lazygit`, `debug`, `test` и др.)
- `lua/custom/search.lua` - общие исключения для Telescope, Neo-tree и grug-far
- `lua/custom/layout.lua` — управление раскладкой macOS
- `lua/custom/structure.lua` и `queries/*/textobjects.scm` - объекты кода и навигация по аргументам
- `colors/mono.lua` — монохромная цветовая схема (генерируется из `mono-theme`)
- `KEYMAPS.md` — полный справочник хоткеев
- `SPEC.md` — заметки по архитектуре и инвариантам конфига

## Зависимости

- Neovim (актуальная стабильная версия через Homebrew)
- `ripgrep`, `fd`, `git`, `lazygit`, `tree-sitter-cli`
- Nerd Font (например, `JetBrainsMono Nerd Font Mono`)
- `brew install daipeihust/tap/im-select` для автоматической смены раскладки на macOS
- Go для сборки CursorTab. Для AI-подсказок отдельно нужен локальный Sweep на порту 18081
- `~/.local/bin/project-ruff` из dotfiles для Python LSP и форматирования. Скрипт выбирает Ruff проекта или версию Mason

## Проверка редактора

После установки плагинов, парсеров и инструментов Mason выполни из корня конфига в отдельном процессе Neovim.

```sh
nvim --headless -n -i NONE --cmd 'lua vim.lsp.enable = function() end' +'luafile tests/editor.lua' +cquit
nvim --headless -n -i NONE --cmd 'lua vim.lsp.enable = function() end' +'luafile tests/search.lua' +cquit
```

Тесты подменяют вызовы im-select, проверяют ввод, отступы, подсветку, выбор определений и обмен аргументов, запускают настоящий Ruff на временном файле. Скрипт сам завершает процесс, при сбое команда возвращает ненулевой код.

Проверки поиска создают временный Git-репозиторий. В нём запускаются fd, ripgrep, Telescope и grug-far с выборочной и массовой заменой.
