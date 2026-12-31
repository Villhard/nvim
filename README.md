# nvim

Личная конфигурация Neovim на Lua с темой из [Villhard/mono-theme](https://github.com/Villhard/mono-theme). Подключается как внешний репозиторий в [Villhard/dotfiles](https://github.com/Villhard/dotfiles).

## Установка

```bash
git clone https://github.com/Villhard/nvim.git ~/.config/nvim
nvim
```

## Структура

- `init.lua` - порядок запуска модулей
- `lua/custom/` - опции, клавиши, автокоманды и сборка плагинов в `options.lua`, `keymaps.lua`, `autocmds.lua`, `packages.lua`
- `lua/custom/plugins/init.lua` - явный список плагинных модулей в порядке загрузки
- `lua/custom/plugins/` — модульные конфиги плагинов (`editor`, `telescope`, `neo-tree`, `lazygit`, `debug`, `test` и др.)
- `lua/custom/search.lua` - общие исключения для Telescope, Neo-tree и grug-far
- `lua/custom/layout.lua` — управление раскладкой macOS
- `lua/custom/structure.lua` и `queries/*/textobjects.scm` - объекты кода и навигация по аргументам
- `colors/mono.lua` — монохромная цветовая схема (генерируется из `mono-theme`)
- `KEYMAPS.md` — полный справочник хоткеев
- `SPEC.md` — заметки по архитектуре и инвариантам конфига

## Зависимости

- Neovim 0.12 (проверено на macOS с 0.12.6 и Ubuntu с 0.12.7), make и компилятор C
- `ripgrep`, `fd`, `git`, `lazygit`, `tree-sitter-cli`
- Nerd Font (например, `JetBrainsMono Nerd Font Mono`)
- `brew install daipeihust/tap/im-select` для автоматической смены раскладки на macOS
- Go для сборки CursorTab. Для AI-подсказок отдельно нужен локальный Sweep на порту 18081
- `~/.local/bin/project-ruff` из dotfiles для Python LSP и форматирования. Скрипт выбирает Ruff проекта или версию Mason

## Версии плагинов

При первой установке `vim.pack` берёт ревизии из `nvim-pack-lock.json`. Для уже установленного профиля после `git pull` перезапусти Neovim, выполни `:lua vim.pack.update(nil, { target = 'lockfile' })`, проверь список и подтверди изменения. Затем перезапусти редактор. Для обновления до новых версий используй `:lua vim.pack.update()`. Проверяй diff lockfile вместе с конфигом. Версии инструментов Mason и парсеров Treesitter устанавливаются отдельно.

## Проверка редактора

После первого запуска дождись установки плагинов и парсеров Treesitter, включая YAML и SQL. В редакторе выполни `:MasonToolsInstallSync`, чтобы дождаться установки инструментов Mason. Затем из корня установленного конфига запусти тесты.

```sh
bash tests/run.sh
```

Для пробного переноса в отдельный `HOME` выбери короткий путь. Если `vim.loader` выдаёт `ENAMETOOLONG`, закодированный путь к модулю не помещается в имя файла кеша. В тесте на Mac помогло перенести временный профиль ближе к корню.

Четыре процесса без интерфейса проверяют ввод, отступы, раскладку с подменой im-select, Ruff, поиск и замены во временном Git-репозитории, стартовый экран, горячие клавиши, ревизии плагинов и перезапуск настоящих ty и Ruff. При ошибке скрипт завершается с ненулевым кодом.

На macOS отдельно проверь в терминале переключение RU/EN после Esc и возврата в Insert, Alt-j/k и контраст обеих тем. Для проверки AI нужен запущенный Sweep, для отладки - реальные проекты с pytest или go test и адаптерами Mason.
