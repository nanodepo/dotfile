-- ============================================================================
-- format.lua — форматирование кода через conform.nvim.
--
-- conform.nvim — это "оркестратор": он не форматирует сам, а запускает
-- внешние утилиты в нужном порядке и через нужный API.
--
-- Для Go запускаем ЦЕПОЧКОЙ:
--   1. goimports — добавляет/удаляет недостающие импорты + базовый gofmt
--   2. gofumpt   — строгий gofmt-поверх (без него код просто остался бы
--                  отформатированным как gofmt; gofumpt чуть строже).
--
-- Альтернатива форматированию через conform — vim.lsp.buf.format() (gopls
-- умеет форматировать). Но gopls форматирует только goimports-нейтрально
-- и не вызывает gofumpt; conform даёт точный контроль.
-- ============================================================================

return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },     -- грузим прямо перед сохранением — не раньше
    cmd = { "ConformInfo" },       -- :ConformInfo покажет, что conform думает про текущий буфер
    keys = {
        {
            "<leader>cF",
            function() require("conform").format({ async = true, lsp_fallback = true }) end,
            mode = { "n", "v" },
            desc = "Форматировать буфер (вручную)",
        },
    },
    opts = {
        -- Карта filetype -> список форматтеров. Несколько в массиве запускаются ПОСЛЕДОВАТЕЛЬНО.
        formatters_by_ft = {
            go = { "goimports", "gofumpt" },
            lua = { "stylua" },
            python = { "ruff_fix", "ruff_format" },
            javascript = { "prettier" },
            typescript = { "prettier" },
            svelte = { "prettier" },
            html = { "prettier" },
            css = { "prettier" },
            rust = { "rustfmt" },
            php = { "php_cs_fixer" },
        },
        formatters = {
            prettier = {
                require_cwd = true,
            },
            php_cs_fixer = {
                require_cwd = true,
            },
        },
        -- Автоформат при сохранении — главная фишка.
        format_on_save = {
            timeout_ms = 1000,           -- если форматтер не уложился в секунду — пропустить
            lsp_fallback = true,         -- если форматтера нет → попробовать LSP (gopls)
        },
        -- Уведомлять, если форматтер упал. Полезно: иначе можно долго не замечать.
        notify_on_error = true,
    },
}

