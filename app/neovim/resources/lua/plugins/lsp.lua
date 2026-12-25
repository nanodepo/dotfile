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
        if vim.fn.executable("gopls") == 1 then
            vim.lsp.config("gopls", {
                on_attach = on_attach,
                capabilities = capabilities,
                settings = {
                    gopls = {
                        analyses = {
                            unusedparams = true,
                            shadow = true,
                            unusedwrite = true,
                            useany = true,
                        },
                        staticcheck = true,
                        gofumpt = true,
                        hints = {
                            assignVariableTypes = true,
                            compositeLiteralFields = true,
                            compositeLiteralTypes = true,
                            constantValues = true,
                            functionTypeParameters = true,
                            parameterNames = true,
                            rangeVariableTypes = true,
                        },
                        completeUnimported = true,
                        usePlaceholders = true,
                    },
                },
            })
            vim.lsp.enable("gopls")
        end

        -- pyright — Python language server
        if vim.fn.executable("pyright") == 1 then
            vim.lsp.config("pyright", {
                on_attach = on_attach,
                capabilities = capabilities,
            })
            vim.lsp.enable("pyright")
        end

        -- ts_ls — JS/TS language server
        if vim.fn.executable("typescript-language-server") == 1 or vim.fn.executable("vtsls") == 1 then
            vim.lsp.config("ts_ls", {
                on_attach = on_attach,
                capabilities = capabilities,
            })
            vim.lsp.enable("ts_ls")
        end

        -- svelte — Svelte language server
        if vim.fn.executable("svelteserver") == 1 then
            vim.lsp.config("svelte", {
                cmd = { "svelteserver", "--stdio" },
                on_attach = on_attach,
                capabilities = capabilities,
            })
            vim.lsp.enable("svelte")
        end

        -- html — HTML language server
        if vim.fn.executable("vscode-html-language-server") == 1 then
            vim.lsp.config("html", {
                on_attach = on_attach,
                capabilities = capabilities,
            })
            vim.lsp.enable("html")
        end

        -- cssls — CSS language server
        if vim.fn.executable("vscode-css-language-server") == 1 then
            vim.lsp.config("cssls", {
                on_attach = on_attach,
                capabilities = capabilities,
            })
            vim.lsp.enable("cssls")
        end

        -- rust_analyzer — Rust language server
        if vim.fn.executable("rust-analyzer") == 1 then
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
        end

        -- phpactor — PHP language server (ADR 0028)
        if vim.fn.executable("phpactor") == 1 then
            vim.lsp.config("phpactor", {
                on_attach = on_attach,
                capabilities = capabilities,
            })
            vim.lsp.enable("phpactor")
        end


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
