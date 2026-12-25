-- ============================================================================
-- treesitter.lua — современная подсветка синтаксиса и индентация.
--
-- nvim-treesitter перешёл на новый API: старого модуля
-- require("nvim-treesitter.configs") больше нет. Теперь сам плагин отвечает за
-- установку парсеров, а подсветка/indent включаются через встроенный API nvim.
-- ============================================================================

local languages = {
    "go", "gomod", "gosum", "gowork",
    "lua", "vim", "vimdoc", "query",
    "bash", "json", "yaml", "toml",
    "markdown", "markdown_inline",
    "gitcommit", "gitignore", "diff",
    "python", "javascript", "typescript", "tsx",
    "rust", "php", "phpdoc", "html", "css",
    "svelte",
}

return {
    "nvim-treesitter/nvim-treesitter",
    -- Новый nvim-treesitter явно просит не lazy-load'ить плагин.
    lazy = false,
    build = ":TSUpdate",
    config = function()
        require("nvim-treesitter").setup({
            install_dir = vim.fn.stdpath("data") .. "/site",
        })

        vim.api.nvim_create_autocmd("FileType", {
            pattern = languages,
            callback = function()
                -- Если парсер для языка ещё не установлен, не показываем красную
                -- ошибку на каждый открытый файл. Парсеры можно поставить через :TSInstall.
                local ok = pcall(vim.treesitter.start)
                if ok then
                    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
