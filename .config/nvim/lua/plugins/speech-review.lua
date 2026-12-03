local plugin_dir = vim.fn.expand("~/dev/speech-review.nvim-worktrees/feat-first-draft")

return {
    {
        dir = plugin_dir,
        name = "speech-review.nvim",
        lazy = false,
        dependencies = {
            "nvim-telescope/telescope.nvim",
        },
        config = function()
            require("speech_review").setup({
                review = {
                    directory = vim.fn.getcwd(),
                    prefix = "review-",
                },
                integrations = {
                    "gitlab",
                    "opencode",
                    picker = "telescope",
                },
                keymaps = {
                    comment_save_close = "<M-CR>",
                    speech = "<F9>",
                },
            })
        end,
    },
}
