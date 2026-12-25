-- Предпросмотр Markdown в браузере с синхронной прокруткой.
return {
    "iamcco/markdown-preview.nvim",
    ft = { "markdown" },
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    build = function()
        vim.fn["mkdp#util#install"]()
    end,
    keys = {
        {
            "<leader>m",
            "<cmd>MarkdownPreviewToggle<CR>",
            ft = "markdown",
            desc = "Переключить предпросмотр Markdown",
        },
    },
}
