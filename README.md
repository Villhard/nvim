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
- `lua/custom/layout.lua` — хелперы для навигации по окнам и работы с русской раскладкой
- `colors/mono.lua` — монохромная цветовая схема (генерируется из `mono-theme`)
- `KEYMAPS.md` — полный справочник хоткеев
- `SPEC.md` — заметки по архитектуре и инвариантам конфига

## Зависимости

- Neovim (актуальная стабильная версия через Homebrew)
- `ripgrep`, `fd`, `git`, `lazygit`, `tree-sitter-cli`
- Nerd Font (например, `JetBrainsMono Nerd Font Mono`)
