# Конфигурация Neovim

## Назначение

Повседневный редактор для Python, Go, JS/TS, HTML, CSS, Dockerfile, CI YAML, SQL и protobuf, включая отладку. PyCharm и GoLand остаются для сложных рефакторингов и баз данных; другие языки и форматы пока вне рамок конфигурации.

Внешний терминал - agterm. В Neovim `<leader>ft` открывает и скрывает нижний терминал, сохраняя сессию. Для перехода из Terminal в Normal нажми Esc дважды. HTTP-запросы (`.http`) выполняются внешним CLI `hurl`.

## Архитектура

- `init.lua` подключает options, keymaps, autocmds, packages и plugins. Лидеры устанавливаются до маппингов, хуки сборки до первого `vim.pack.add`.
- Порядок задан в `lua/custom/plugins/init.lua`. Telescope настраивается один раз до LSP. Форматирование и LSP используют общий путь из `custom.project_ruff`.
- `nvim-pack-lock.json` хранит публичные URL и проверенные ревизии плагинов. После обновления запускай `bash tests/run.sh` (см. [README.md](README.md)).
- Language servers, форматтеры и debug adapters устанавливаются через mason (`mason-tool-installer`), а не системными средствами.
- В [colors/mono.lua](colors/mono.lua) генератор `~/.config/mono-theme/mono.py` меняет только палитру между `-- mono:begin` и `-- mono:end`; подсветка ниже задается вручную. Источник правил темы - `~/Documents/notes/projects/mono-theme/mono-theme.md`, раздел Neovim.

## Контракты

- В каждом окне отдельно включаются путь с nvim-navic (`Space u p`) и относительные номера в Normal (`Space u n`). Оба выключены при старте. В окне уже 60 колонок видно только имя файла. Без символов LSP остаётся путь.
- Минимальный контраст на фоне и строке курсора для комментариев 3:1, для ключевых слов 4.5:1.

### Клавиши и раскладки

- Маппинги следуют конвенции LazyVim (см. полную шпаргалку в [KEYMAPS.md](KEYMAPS.md)): `<leader>e` - дерево файлов, `<leader><space>` / `<leader>ff` - файлы, `<leader>/` / `<leader>sg` - grep по проекту, `<leader>,` / `<leader>fb` - буферы, `<leader>fr` - недавние, `<leader>ft` - нижний терминал, `<leader>gg` - LazyGit, `<leader>c*` - код (`ca`/`cr`/`cf`/`cd`/`ce`/`cl`), `<leader>s*` - поиск, `<leader>u*` - toggles (`uw`/`uh`/`ub`/`ud`/`uf`/`ua`/`up`/`un`), `<leader>d*` - отладка, `<leader>t*` - тесты, `<leader>w*` - окна. Сохранение - `<C-s>`, направляющая - 120 колонок.
- Встроенные команды Vim и стандартные shortcuts плагинов, включая `<`/`>` в Neo-tree, Shift+Tab в completion и встроенные `[b`/`]b`, `[d`/`]d`, `K`, сохраняются. Подсказки префиксов и повторяемый submode `<leader>w` обслуживает `mini.clue` (`delay = 300`); `which-key.nvim` не используется.
- Раскладка управляется модулем `lua/custom/layout.lua` через системный `im-select`: при `InsertLeave`, `CmdlineLeave`, `TermLeave` и `FocusGained` (в Normal) раскладка асинхронно переключается на `com.apple.keylayout.ABC`, а при `InsertEnter` возвращается раскладка, сохранённая при последнем `InsertLeave`. Устаревшие ответы после возврата в Insert или потери фокуса игнорируются. Переключения выполняются последовательно. `langmap` остаётся страховкой на ~40 мс окно переключения; RU-дублей маппингов нет.
- Окна: фокус - `<C-h/j/k/l>`, быстрые сплиты - `<leader>-` (вниз) и `<leader>|` (вправо), остальное - в submode `<leader>w` (`h/j/k/l`, `v`/`s`, `d`/`q`, `o`, `e`, `x`/`r`, `,`/`.`/`-`/`=`). Встроенный `<C-w>` сохранён, но не обязателен. `<Esc><Esc>` для выхода из terminal mode задан buffer-local только в нижнем терминале `<leader>ft`, чтобы не замедлять `Esc` в LazyGit.
- `mini.move` двигает строку или выделение через Alt-j/k без пересчёта отступов. Серия перемещений отменяется за один шаг. В Visual `<` и `>` восстанавливают выделение, `<leader>cd` дублирует выделенный текст без использования регистров. В Normal дублируется строка.
- `<leader>ce` показывает диагностику под курсором, `<leader>cl` вызывает `:lsp restart` для клиентов текущего буфера.
- Option+Backspace (`<M-BS>`) в Insert удаляет предыдущее слово по стандартной семантике `<C-w>` и сохраняет Insert.
- Git (buffer-local): `]h`/`[h` - переход по hunks, `<leader>ghs`/`ghr` - stage/reset hunk, `<leader>ghS`/`ghR` - stage/reset буфера, `<leader>ghp`/`ghi` - preview hunk, `<leader>ghb` - blame line, `<leader>ghd`/`ghD` - diff с индексом / предыдущим коммитом, `<leader>ghf`/`ghq` - hunks репозитория/файла в quickfix list, `<leader>ub`/`ud` - toggle blame/word diff.
- Diagnostics: без inline-текста и virtual lines; значки и подчеркивания WARN и выше сохраняются. Встроенные `[d`/`]d` переходят к сообщениям и открывают float без перехвата фокуса, `<leader>sd` открывает Telescope diagnostics.

### Completion, AI и snippets

- Локальные шаблоны живут в `lua/custom/snippets.lua`. Blink добавляет слова буферов от трёх символов с приоритетом -5. Документация появляется через 500 мс.
- `<leader>ua` переключает CursorTab. Он запускается один раз при первом подключении интерфейса (`UIEnter`). В фоновом режиме без интерфейса Neovim не запускает процесс CursorTab и не опрашивает Sweep.
- Statusline проверяет RPC-канал и отдельно локальный HTTP /health при подключении интерфейса, возврате фокуса и входе в Insert с интервалом от 15 секунд. Проверка не отправляет код. HTTP 200 не гарантирует генерацию.
- blink.cmp использует preset `enter`: `<CR>` принимает выбранный item перед остатком слова; без выбранного item сохраняет обычное поведение Enter. Tab не принимает items blink.
- В Insert Tab принимает готовую подсказку CursorTab независимо от видимости меню blink и закрывает меню после приема. Если AI-подсказки нет, порядок: LuaSnip вперед, native fallback. Ожидающий AI не перехватывает Tab и не ставит прием будущего результата в очередь. Shift-Tab - LuaSnip назад/fallback, без partial accept AI.
- В Normal нет AI mapping Tab: сохраняется native jumplist. Esc отклоняет подсказки.
- CursorTab работает только в Insert через native UI, не как источник blink: сохраняются replacements, deletions, переходы курсора и штатные приглушенные overlays.
- Privacy mode включен, отправка данных для обучения отключена. Стандартные исключения upstream покрывают `.env`, файлы ключей, gitignored-файлы и служебные буферы. Контекст может включать недавние файлы и историю правок: исключения не гарантируют отсутствие секретов во всем межфайловом контексте.

### Структура кода

- В Python, Go, TypeScript и TSX модуль `lua/custom/structure.lua` использует локальные `queries/*/textobjects.scm`. Объекты mini.ai `F` и `c` выбирают самое узкое определение под курсором (функция и класс, в Go вместо класса struct). Пустое тело не выделяется. Объект `f` по-прежнему отвечает за вызов.
- `[f` и `]f` ведут к началам определений. `[x` и `]x` идут по соседним аргументам ближайшего вызова. `<leader>c[` и `<leader>c]` меняют их местами одним редактированием, сохраняя разделитель и перемещая курсор вместе с аргументом. Обмен через комментарий заблокирован. Штатные `[a`, `]a`, `[A`, `]A` сохранены.

### Скобки, отступы и форматирование

- nvim-autopairs работает только в Insert с `check_ts = true` и стандартными правилами, без собственных правил по языкам. Открывающий символ вставляет пару; Backspace удаляет пустую пару; закрывающий символ перед таким же переводит курсор через него; Enter разделяет пару по строкам. Кавычки не образуют пары после буквы и внутри отмеченной treesitter строки. При открытом меню blink `<CR>` принимает item, иначе через fallback доходит до autopairs. Normal не меняется; оборачивание выделения - `sa` из mini.surround.
- Парные скобки, теги и ключевые слова (`if`/`elif`/`else`/`end` и т.п.) подсвечивает и связывает по `%` плагин `vim-matchup` ([lua/custom/plugins/matchup.lua](lua/custom/plugins/matchup.lua)) с `deferred = 1`, `offscreen = { method = 'popup' }` и отключённым виртуальным текстом конца блока (`matchup_treesitter_disable_virtual_text = 1`).
- Отступы как в PyCharm/GoLand: 4 пробела, для Lua, JS, TS, JSON, HTML и CSS - 2; tab отображается шириной 4 колонки. Приоритет: `.editorconfig`, затем определенная guess-indent ширина, затем ftplugins и defaults. В файле с табуляцией уровень равен одному tab (`shiftwidth = 0`).
- guess-indent в `lua/custom/plugins/editor.lua` запускается на `FileType` после ftplugins, не на `BufReadPost`, результат которого они перезаписали бы.
- Для Go, HTML и YAML остаются встроенные отступы при активной подсветке Treesitter. В YAML после `- name: value` пустая строка сразу выравнивается по ключу.
- В Python `<leader>cf` для посимвольного и построчного выделения запускает только `ruff_format`. Прямоугольное выделение отклоняется. Для буфера и сохранения действуют оба шага Ruff.
- Python использует `python#GetIndent`, не treesitter: убранный вручную отступ пустой строки не возвращается; после `return`, `raise`, `pass`, `break`, `continue` строка выходит из блока; внутри скобок - один уровень с закрывающей скобкой на уровне открывающей строки (`g:python_indent`), как в ruff format.
- `<leader>uf` меняет `b:disable_autoformat` только в текущем буфере с настроенным format-on-save. Ручное форматирование остаётся доступным.
- conform форматирует при сохранении только filetypes из `formatters_by_ft` и сообщает об ошибках форматтера (`notify_on_error = true`). Для остальных не запускается и LSP fallback. ruff не предоставляет hover, чтобы не конкурировать с ty.
- Для Python LSP и оба шага форматирования (`ruff check --fix`, затем `ruff format`) используют `~/.local/bin/project-ruff`. Сервер запускается из корня проекта открытого файла, форматтер ищет Ruff от каталога файла. Поиск ближайшего `.venv/bin/ruff` заканчивается на границе Git-репозитория. При отсутствии Ruff используется Mason. Ошибка проектного Ruff видна пользователю. Правила берутся из конфигурации проекта, без неё действуют defaults Ruff.

### Тесты и отладка

- Neotest использует pytest и neotest-golang. `<leader>td` передаёт strategy dap, `<leader>tl` сохраняет стратегию последнего запуска, `<leader>tS` даёт выбор активной позиции. Команды Summary остаются штатными.
- `<leader>dr` повторяет DAP, `<leader>de` вычисляет выражение в Normal и Visual. `<leader>dB` игнорирует пустое условие. `<leader>dC` очищает все точки только при явном подтверждении.

### Тема и UI

- Подсветка ссылок сохраняется, пока хотя бы один подключённый к буферу LSP поддерживает `textDocument/documentHighlight`. `<leader>uh` переключает inlay hints только в текущем буфере.
- Фон `mono` следует оформлению macOS. Цвета кода задает treesitter: группы `@lsp.*`, кроме `@lsp.mod.deprecated`, очищаются, чтобы semantic tokens не перекрывали тему.
- Диагностика (`Diagnostic*`), git (`Added`, `Changed`, `Removed`, используемые gitsigns) и neotest используют цвета состояний текущей палитры, не фиксированные цвета. Значки файлов в обеих темах используют обычный цвет текста. Devicons API предоставляет `mini.icons`, без отдельного nvim-web-devicons.
- Neo-tree: `subtle` для панели и неактивных вкладок, `elevated` для выбранной строки и активной вкладки, `muted` для второстепенных подписей.
- CursorTab: `muted` для ghost text и символов перехода; `remove`/`add`/`change` для фона удаления/добавления/изменения; `fg` на `elevated` для подписей перехода.
- Парные скобки и слова (`vim-matchup`): `MatchParen` - инверсия `bg` на `fg` жирным, `MatchWord` - `fg` на `elevated` жирным с подчёркиванием.
- Роли восстанавливаются ручными highlights при каждом `:colorscheme mono` в обеих темах. `GitSignsStaged*` и `GitSignsDiffStaged` предварительно очищаются: gitsigns иначе не пересчитает уже заданные цвета staged-состояний.

### Файлы и поиск

- Для обычных файлов включён штатный swap для восстановления несохранённых правок. `undofile` сохраняет историю отмен после записи.
- [Neo-tree](lua/custom/plugins/neo-tree.lua): `<leader>e` переключает панель и показывает текущий файл. В панели `<leader>y` копирует абсолютный путь выбранного файла или каталога в системный clipboard. Панель следует за буфером, сохраняя раскрытые каталоги; показ файла вне корня не меняет cwd. Winbar выбирает Files / Buffers / Git; `<`/`>` переключают источники, `H` показывает отфильтрованное, `?` открывает справку, `P` переключает preview.
- Dotfiles и обычные gitignored-файлы видимы. Перечисленные зависимости/кэши, `docs/nxs/briefs/archive` и `docs/nxs/plans/completed` фильтруются с возможностью показа, не скрываются навсегда.
- [Telescope](lua/custom/plugins/telescope.lua): имя файла первым, сортировка по возрастанию, ввод сверху. Flex layout вертикален только при ширине менее 120 колонок и высоте не менее 40 строк; иначе горизонтален, при нехватке места может скрыть preview. Поиск в текущем буфере (`<leader>sb`) и `vim.ui.select` используют компактные dropdowns.
- `<leader>,` и `<leader>fb` открывают buffer picker, `<leader><space>` и `<leader>ff` - find files, `<leader>fr` - recent files, `<leader>/` и `<leader>sg` - grep по проекту, `<leader>ss` - символы текущего файла, `<leader>sS` - workspace symbols. Список поисков открывается командой `:Telescope`, без отдельного mapping. Встроенные `[b`/`]b` циклически переключают listed buffers.
- `<leader><Tab>` открывает альтернативный буфер окна. `<leader>bo` из файлового буфера закрывает остальные listed-буферы обычных файлов без несохранённых изменений через mini.bufremove, сохраняя окна и терминалы. `<leader>fy` копирует абсолютный путь текущего файла.
- `<leader>bd` закрывает буфер через `mini.bufremove`, сохраняя окна и splits, даже если буфер открыт в нескольких окнах. Замена: listed alternate buffer, предыдущий listed buffer, затем новый безымянный listed buffer. При несохраненных изменениях требуется подтверждение; отмена сохраняет текст и раскладку.
- Поиск по умолчанию включает скрытые и gitignored-файлы. `<leader>fF` и `<leader>sG` применяют ignore-правила fd и ripgrep, сохраняя dotfiles. Обе пары используют свежие списки аргументов при каждом вызове.
- `lua/custom/search.lua` задаёт исключения для fd, ripgrep, Telescope и Neo-tree по целым компонентам пути на любой глубине. Только Neo-tree дополнительно скрывает `thumbs.db`. Фильтры дерева снимаются через `H`.
- `<leader>sR` открывает grug-far с ripgrep в режиме с учётом ignore-правил. Положительные glob в Files Filter и явные пути могут переопределять фильтрацию. Sync работает по строкам результата, Replace заново выполняет запрос и не учитывает ручное сокращение списка.

## Зависимости и эксплуатация

- Иконки требуют Nerd Font, выбранного в терминале.
- Telescope требует `fd` и `rg` в `PATH` процесса Neovim. При запуске GUI он может отличаться от интерактивной оболочки; конфигурация не устанавливает эти команды и не меняет настройки терминала.
- AI использует существующий Sweep server: `http://127.0.0.1:18081/v1/completions`, модель `sweep-next-edit`, до 256 выходных токенов. Сервер управляется вне Neovim; при его недоступности обычный completion и snippets продолжают работать.
- Go-daemon CursorTab собирается hook `PackChanged` при установке/обновлении; Go должен быть в `PATH` Neovim. После пересборки работающего daemon - `:CursortabRestart`, проверка RPC-соединения - `:CursortabStatus`.

## Известные ограничения

- eslint требует `eslint.config.*` и пакет `eslint` в проекте, иначе ничего не сообщает.
- Стандартный каталог схем taplo не загружается: схема явно задана только для `pyproject.toml`. Корень taplo требует `.git` или `taplo.toml`.
- Для Dockerfile и SQL нет форматтера; sqls предоставляет только подсказки.

## Неочевидные решения

- `vim.pack` вместо lazy.nvim: входит в Neovim и поддерживает восстановление ревизий; возможная замена затронет только загрузку плагинов.
- neotest-golang вместо заброшенного neotest-go.
- `hurl` вместо kulala.nvim: с v6.33.1 последний требует закрытый `kulala-core` с лицензионным токеном (README плагина).
- nvim-autopairs вместо mini.pairs: учет treesitter и обработка кавычек по языкам.
- Встроенные отступы Python выбраны потому, что treesitter игнорирует отступ пустой строки и возвращает вручную убранный отступ после поля dataclass. Поведение PyCharm задает `PyBlock.getChildAttributes` (JetBrains/intellij-community, `python/python-syntax-core`, `PyBlock.java`): `dedentAfterLastStatement` учитывает `return`, `raise`, `pass`, `...`, но не пустые строки.
