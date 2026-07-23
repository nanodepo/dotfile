-- ============================================================================
-- cmp.lua — автодополнение через blink.cmp.
--
-- blink.cmp — современная альтернатива nvim-cmp:
--   * быстрее (нативный fuzzy-matcher на Rust);
--   * проще конфигурируется (один opts вместо десятка cmp.setup() вызовов);
--   * совместима со снippets-движками и LSP "из коробки".
--
-- Логика управления (preset = "default"):
--   <C-Space>     — открыть/закрыть меню вручную
--   <C-y>         — подтвердить выбор
--   <C-n>/<C-p>   — следующий/предыдущий вариант
--   <C-e>         — отменить (скрыть меню)
--   <Tab>/<S-Tab> — навигация внутри snippet'ов
--   <C-k>         — signature help (всплывающая помощь по параметрам функции)
--
-- Если хочется "как в VSCode" (Tab подтверждает) — поменяйте preset на "super-tab".
-- ============================================================================

return {
    "saghen/blink.cmp",
    -- blink.cmp поставляется с собранными бинарниками для конкретных тегов,
    -- поэтому фиксируем версию — иначе lazy будет тянуть последний main и
    -- может потребовать локальную сборку через cargo.
    version = "*",
    event = { "InsertEnter", "CmdlineEnter" },  -- грузим при входе в режим вставки
    opts = {
        keymap = { preset = "default" },

        appearance = {
            -- На некоторых терминалах иконки blink выглядят кривовато без этого флага.
            use_nvim_cmp_as_default = false,
            -- Подгружать иконки из nvim-web-devicons, чтобы стиль был общий.
            nerd_font_variant = "mono",
        },

        completion = {
            -- Меню автодополнения
            menu = {
                border = "rounded",
                draw = {
                    -- Колонки: иконка-тип | сам текст | источник (LSP/buffer/path)
                    columns = {
                        { "label", "label_description", gap = 1 },
                        { "kind_icon", "kind",          gap = 1 },
                        { "source_name" },
                    },
                },
            },
            -- Документация во всплывающем окне справа от меню
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 200,
                window = { border = "rounded" },
            },
            -- Показывать "призрачный" текст — превью того, что будет вставлено
            ghost_text = { enabled = true },
        },

        -- Источники, откуда брать варианты автодополнения.
        -- "lsp" — от gopls и других LSP. "path" — пути файлов. "buffer" — слова из открытых буферов.
        -- "snippets" — встроенный движок vim.snippet (нативный, без сторонних плагинов).
        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
        },

        -- Подсветка сигнатуры функции (показывает, на каком вы аргументе)
        signature = { enabled = true, window = { border = "rounded" } },
    },
    -- opts_extend — указывает lazy.nvim сливать таблицы в этих полях, а не заменять.
    -- Полезно, если потом разделите конфиг blink.cmp по нескольким файлам.
    opts_extend = { "sources.default" },
}
