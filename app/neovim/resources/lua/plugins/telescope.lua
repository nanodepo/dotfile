-- ============================================================================
-- telescope.lua — универсальный fuzzy finder (замена fzf + fzf.vim).
--
-- Зачем: быстрый поиск файлов, поиск по содержимому (grep), список буферов,
-- результатов LSP (определения, ссылки), помощь, командная история и т.д.
-- Под капотом использует ripgrep (для grep) и fd (для поиска файлов) — оба
-- уже установлены в системе.
--
-- Базовые маппинги (под <leader>f...):
--   <leader>ff — find files          (поиск файла по имени)
--   <leader>fg — live grep           (поиск по содержимому проекта)
--   <leader>fb — buffers             (переключение между открытыми буферами)
--   <leader>fh — help tags           (поиск по справке vim)
--   <leader>fr — recent files        (недавно открытые)
--   <leader>fs — document symbols    (символы текущего файла — функции и т.д.)
-- ============================================================================

return {
    "nvim-telescope/telescope.nvim",
    -- Следим за master telescope.nvim — он у них стабильный, релизы редкие.
    -- Если захочется зафиксироваться на стабильной линии — поставьте
    -- branch = "0.1.x" (это именно ветка, а не glob тэгов).
    dependencies = { "nvim-lua/plenary.nvim" },
    -- cmd = "Telescope" — плагин подгружается при первом запуске :Telescope...
    -- keys = {...} — или при первом нажатии маппинга. lazy.nvim сам сообразит.
    cmd = "Telescope",
    keys = {
        { "<leader>ff", "<cmd>Telescope find_files<CR>",  desc = "Найти файл" },
        { "<leader>fg", "<cmd>Telescope live_grep<CR>",   desc = "Поиск по содержимому" },
        { "<leader>fb", "<cmd>Telescope buffers<CR>",     desc = "Список буферов" },
        { "<leader>fh", "<cmd>Telescope help_tags<CR>",   desc = "Справка vim" },
        { "<leader>fr", "<cmd>Telescope oldfiles<CR>",    desc = "Недавние файлы" },
        { "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", desc = "Символы в файле" },
    },
    opts = {
        defaults = {
            -- Команда поиска файлов: fd с показом скрытых, но без .git.
            -- Telescope сам подставит её в find_files-провайдер.
            file_ignore_patterns = { "^.git/", "node_modules/", "vendor/" },
            -- Превью включено по умолчанию. Если терминал тормозит — можно отключить:
            -- preview = false,
            layout_strategy = "horizontal",
            layout_config = {
                horizontal = { preview_width = 0.55 },
                prompt_position = "top",
            },
            sorting_strategy = "ascending",  -- результаты сверху вниз (под prompt_position=top)
        },
        pickers = {
            find_files = {
                hidden = true,  -- показывать скрытые файлы (например, dotfiles в корне проекта)
            },
        },
    },
}
