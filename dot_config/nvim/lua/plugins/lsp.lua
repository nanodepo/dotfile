-- ============================================================================
-- lsp.lua — настройка LSP (Language Server Protocol) для Go и других языков.
--
-- LSP — это протокол, через который nvim общается с языковым сервером
-- (для Go это gopls). От gopls приходят: автодополнение, hover-документация,
-- переходы к определению, ссылки, диагностика (ошибки/предупреждения),
-- code actions, переименования и т.д.
--
-- Используем nvim-lspconfig — он содержит готовые "рецепты" подключения
-- для сотен серверов. Сами серверы (gopls и др.) ставятся отдельно через
-- pacman/go install — этим мы уже занимались.
-- ============================================================================

return {
    "neovim/nvim-lspconfig",
    -- LSP грузим при открытии файла, не на старте nvim.
    event = { "BufReadPre", "BufNewFile" },
    -- blink.cmp нужен ДО lspconfig, чтобы получить расширенные capabilities
    -- (что клиент поддерживает богатое автодополнение, snippets и пр.).
    dependencies = { "saghen/blink.cmp" },
    config = function()
        -- ------------------------------------------------------------------
        -- on_attach — функция, которая вызывается, когда LSP-клиент
        -- успешно подключился к буферу. Здесь — буферо-локальные маппинги.
        -- ------------------------------------------------------------------
        local on_attach = function(_, bufnr)
            local map = function(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
            end

            -- Навигация по коду
            map("n", "gd", vim.lsp.buf.definition,     "LSP: перейти к определению")
            map("n", "gD", vim.lsp.buf.declaration,    "LSP: перейти к объявлению")
            map("n", "gr", vim.lsp.buf.references,     "LSP: найти все использования")
            map("n", "gi", vim.lsp.buf.implementation, "LSP: реализации интерфейса")
            map("n", "gt", vim.lsp.buf.type_definition,"LSP: определение типа")

            -- Информация и действия
            map("n", "K",          vim.lsp.buf.hover,        "LSP: документация под курсором")
            map("n", "<leader>rn", vim.lsp.buf.rename,       "LSP: переименовать символ")
            map("n", "<leader>ca", vim.lsp.buf.code_action,  "LSP: code action")
            map("v", "<leader>ca", vim.lsp.buf.code_action,  "LSP: code action (визуальный режим)")
            map("n", "<leader>cf", function() vim.lsp.buf.format({ async = true }) end,
                                                              "LSP: форматировать буфер")

            -- Диагностика (ошибки/предупреждения, которые шлёт сервер)
            map("n", "[d", vim.diagnostic.goto_prev, "Диагностика: предыдущая")
            map("n", "]d", vim.diagnostic.goto_next, "Диагностика: следующая")
            map("n", "<leader>cd", vim.diagnostic.open_float, "Диагностика: окно с описанием")
        end

        -- ------------------------------------------------------------------
        -- capabilities — что наш клиент умеет. blink.cmp расширяет дефолтные
        -- capabilities (snippets, дополнительные types completion items и т.д.).
        -- ------------------------------------------------------------------
        local capabilities = require("blink.cmp").get_lsp_capabilities()

        -- ------------------------------------------------------------------
        -- Глобальные настройки диагностики (как показывать ошибки).
        -- ------------------------------------------------------------------
        vim.diagnostic.config({
            virtual_text = { spacing = 2, prefix = "●" },  -- ошибки текстом прямо в строке
            signs = true,            -- значки в signcolumn слева
            underline = true,        -- подчёркивать места с ошибкой
            update_in_insert = false,-- не обновлять диагностику пока печатаешь — не отвлекает
            severity_sort = true,    -- более серьёзные сверху
        })

        -- ------------------------------------------------------------------
        -- Конкретные серверы.
        -- В nvim 0.11+ официальный путь — vim.lsp.config(name, opts)
        -- и vim.lsp.enable(name). nvim-lspconfig остаётся как источник
        -- дефолтов для gopls (cmd, filetypes, root_markers), но старый
        -- require("lspconfig").gopls.setup(...) больше не используем.
        -- ------------------------------------------------------------------

        -- gopls — Go language server.
        -- Полный список настроек: https://github.com/golang/tools/blob/master/gopls/doc/settings.md
        vim.lsp.config("gopls", {
            on_attach = on_attach,
            capabilities = capabilities,
            settings = {
                gopls = {
                    -- Дополнительные анализаторы — gopls сам подсветит мелкие проблемы.
                    analyses = {
                        unusedparams = true,    -- неиспользуемые параметры функций
                        shadow = true,          -- затенение переменных
                        unusedwrite = true,     -- запись в переменную, которая не читается
                        useany = true,          -- предпочитать any вместо interface{}
                    },
                    staticcheck = true,         -- встроенный staticcheck-анализ
                    gofumpt = true,             -- использовать gofumpt-стиль внутри gopls
                    hints = {
                        -- inlay hints — подсказки имён параметров, типов, прямо в коде
                        assignVariableTypes = true,
                        compositeLiteralFields = true,
                        compositeLiteralTypes = true,
                        constantValues = true,
                        functionTypeParameters = true,
                        parameterNames = true,
                        rangeVariableTypes = true,
                    },
                    -- Если будете использовать build-теги (например, //go:build integration) —
                    -- добавьте сюда: buildFlags = { "-tags=integration" }.
                    completeUnimported = true,  -- автодополнение из пакетов, ещё не импортированных
                    usePlaceholders = true,     -- placeholder'ы для аргументов функции при автодополнении
                },
            },
        })
        vim.lsp.enable("gopls")

        -- pyright — Python language server
        vim.lsp.config("pyright", {
            on_attach = on_attach,
            capabilities = capabilities,
        })
        vim.lsp.enable("pyright")

        -- ts_ls — JS/TS language server
        vim.lsp.config("ts_ls", {
            on_attach = on_attach,
            capabilities = capabilities,
        })
        vim.lsp.enable("ts_ls")

        -- rust_analyzer — Rust language server
        vim.lsp.config("rust_analyzer", {
            on_attach = on_attach,
            capabilities = capabilities,
            settings = {
                ["rust-analyzer"] = {
                    checkOnSave = { command = "clippy" },
                },
            },
        })
        vim.lsp.enable("rust_analyzer")

        -- intelephense — PHP language server
        vim.lsp.config("intelephense", {
            on_attach = on_attach,
            capabilities = capabilities,
        })
        vim.lsp.enable("intelephense")

        -- Включаем inlay hints по умолчанию (nvim 0.10+).
        -- Если в коде стало визуально шумно — отключите тут или переключайте по горячей клавише.
        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
                local client = vim.lsp.get_client_by_id(args.data.client_id)
                if client and client.server_capabilities.inlayHintProvider then
                    vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
                end
            end,
        })
    end,
}
