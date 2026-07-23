-- ============================================================================
-- colorscheme.lua — цветовая схема gruvbox (Lua-форк оригинала).
--
-- Lua-форк (ellisonleao/gruvbox.nvim) выбран вместо classic gruvbox потому,
-- что он "понимает" treesitter highlight groups — то есть подсветка кода
-- через treesitter будет окрашена согласованно. Старый vim-script gruvbox
-- этого не умеет.
-- ============================================================================

return {
    "ellisonleao/gruvbox.nvim",
    -- priority=1000 + lazy=false означают: грузить эту тему ПЕРВОЙ и сразу
    -- при старте nvim. Иначе при холодном старте может на долю секунды
    -- мигнуть дефолтная тема, прежде чем gruvbox применится.
    priority = 1000,
    lazy = false,
    -- opts передаётся в setup() плагина. У gruvbox.nvim много настроек,
    -- здесь — минимум. Полный список: :help gruvbox.txt
    opts = {
        contrast = "medium",          -- "soft" | "medium" | "hard" — насыщенность фона
        transparent_mode = false,     -- true если хочется фон терминала вместо темы
    },
    -- config = function() ... end запускается ПОСЛЕ установки плагина
    -- и ПОСЛЕ применения opts. Здесь активируем тему.
    config = function(_, opts)
        require("gruvbox").setup(opts)
        vim.cmd.colorscheme("gruvbox")
    end,
}
