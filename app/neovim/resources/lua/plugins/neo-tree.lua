-- ============================================================================
-- neo-tree.lua — файловое дерево (замена nerdtree).
--
-- Старые маппинги из init.vim сохранены 1-в-1:
--   <C-n> — открыть/показать дерево слева
--   <C-t> — переключить (toggle)
--   <C-f> — показать текущий файл в дереве
--
-- Дополнительно neo-tree умеет показывать буферы (:Neotree buffers) и git-статус
-- (:Neotree git_status) в том же окне — переключается через source-picker внутри.
-- ============================================================================

return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",  -- разработчики выпускают мажорные ветки; v3 — текущая стабильная
    -- Зависимости загружаются автоматически перед neo-tree:
    dependencies = {
        "nvim-lua/plenary.nvim",         -- общая util-библиотека для Lua-плагинов
        "nvim-tree/nvim-web-devicons",   -- иконки файлов
        "MunifTanjim/nui.nvim",          -- UI-примитивы (попапы, инпуты), которые юзает neo-tree
    },
    -- keys = {...} — lazy.nvim увидит эти комбинации и подгрузит neo-tree
    -- ТОЛЬКО когда вы их нажмёте впервые. Это и есть "ленивая загрузка".
    keys = {
        { "<C-n>", "<cmd>Neotree filesystem reveal left<CR>", desc = "Файловое дерево: открыть" },
        { "<C-t>", "<cmd>Neotree toggle<CR>",                 desc = "Файловое дерево: переключить" },
        { "<C-f>", "<cmd>Neotree reveal<CR>",                 desc = "Файловое дерево: найти текущий файл" },
    },
    opts = {
        close_if_last_window = true,   -- если дерево — последнее окно, закрыть весь nvim
        popup_border_style = "rounded",
        enable_git_status = true,
        enable_diagnostics = true,     -- значки LSP-диагностики рядом с файлами
        filesystem = {
            follow_current_file = { enabled = true },  -- автоматически подсвечивать активный файл
            use_libuv_file_watcher = true,             -- мгновенно реагировать на изменения с диска
            filtered_items = {
                visible = false,
                -- Ничего не фильтруем: дерево всегда показывает все файлы.
                hide_dotfiles = false,
                hide_gitignored = false,
                hide_ignored = false,
                hide_hidden = false,
            },
        },
        window = {
            width = 35,
            mappings = {
                -- Внутри дерева:
                ["<space>"] = "none",  -- освобождаем <space>, чтобы leader работал даже там
                ["o"] = "open",        -- 'o' — открыть файл/раскрыть папку
                ["h"] = "close_node",  -- 'h' — закрыть/свернуть (как в vim — налево)
                ["l"] = "open",        -- 'l' — открыть/развернуть (как в vim — направо)
            },
        },
    },
}
