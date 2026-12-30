# Шпаргалка по клавишам Neovim (LazyVim convention)

`<leader>` = `Space`. После любого префикса (`Space`, `g`, `[`, `]`) через 300 мс всплывает подсказка `mini.clue`.
Раскладка переключается в EN автоматически при выходе из Insert / `:` / терминала (и возвращается в Insert).

## 90% ежедневной работы

### Файлы, поиск, буферы
| Клавиша | Действие |
|---|---|
| `Space Space` или `Space f f` | Найти файл в проекте |
| `Space /` или `Space s g` | Grep (поиск текста по проекту) |
| `Space s b` | Поиск внутри текущего файла |
| `Space s w` | Поиск слова под курсором |
| `Space ,` или `Space f b` | Открытые буферы |
| `Space f r` | Недавние файлы |
| `Space e` | Дерево файлов (Neo-tree); внутри `Space y` копирует путь |
| `[b` / `]b` | Предыдущий / следующий буфер |
| `Space b d` | Закрыть буфер (не ломая сплиты) |
| `Ctrl-s` | Сохранить файл (Normal и Insert) |

### Окна и сплиты (без `Ctrl-w`)
| Клавиша | Действие |
|---|---|
| `Ctrl-h / j / k / l` | Переключить фокус влево / вниз / вверх / вправо |
| `Space \|` / `Space -` | Вертикальный / горизонтальный сплит |
| `Space w d` (или `Space w q`) | Закрыть текущее окно |
| `Space w o` | Закрыть все окна, кроме текущего (`:only`) |
| `Space w …` | **Submode окон** (нажал `Space w` и жми подряд, `Esc` выходит):<br>`h j k l` фокус, `w` пред. окно, `,` `.` уже/шире, `-` `=` ниже/выше, `x` swap, `r` rotate, `v`/`s` сплит, `e` выровнять |

### Код и LSP
| Клавиша | Действие |
|---|---|
| `gd` | Go to Definition (вернуться назад - `Ctrl-o` или `Ctrl-t`) |
| `gr` | Go to References |
| `gI` | Go to Implementation |
| `gy` | Go to Type Definition |
| `K` | Документация / тип под курсором (Hover) |
| `Space c r` | Rename символа |
| `Space c a` | Code Action (фиксы, импорты) |
| `Space c f` | Форматировать файл или выделение. Для Python в Visual используй `v` или `V` (только Ruff format) |
| `[d` / `]d` | Предыдущая / следующая ошибка (открывает float) |
| `Space s d` | Все ошибки проекта (Telescope) |
| `Space s s` / `Space s S` | Символы текущего файла / всего проекта |

### Git и терминал
| Клавиша | Действие |
|---|---|
| `Space g g` | LazyGit |
| `]h` / `[h` | Следующий / предыдущий git hunk |
| `Space g h p` | Preview hunk |
| `Space g h s` / `r` | Stage / Reset hunk (Normal и Visual) |
| `Space g h S` / `R` | Stage / Reset всего файла |
| `Space g h b` | Blame строки |
| `Space g h d` / `D` | Diff с индексом / с последним коммитом |
| `Space f t` | Нижний терминал (выход в Normal - `Esc Esc`) |

## Реже, но под рукой
- **Переключатели UI (`Space u …`):** `u w` перенос строк, `u h` inlay hints, `u b` inline git blame, `u d` word diff.
- **Тесты (`Space t …`):** `t r` ближайший, `t t` текущий файл, `t s` панель summary, `t o` вывод.
- **Отладка (`Space d …`):** `d c` старт/continue, `d b` breakpoint, `d o` step over, `d i` step into, `d O` step out, `d t` stop, `d u` toggle UI.
- **Прочее:** `Space s r` повторить последний поиск Telescope, `Space s k` поиск по всем маппингам, `Space s n` файлы конфига Neovim, `Opt-Backspace` в Insert удаляет слово.
