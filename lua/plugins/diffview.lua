vim.pack.add({ "https://github.com/sindrets/diffview.nvim" })

require("diffview").setup({
	enhanced_diff_hl = true,
})

local set = vim.keymap.set
set("n", "<leader>gr", "<cmd>DiffviewOpen origin/master...HEAD<CR>", { desc = "Review branch vs origin/master" })
set("n", "<leader>gR", "<cmd>DiffviewOpen<CR>", { desc = "Review working tree" })
set("n", "<leader>gH", "<cmd>DiffviewFileHistory %<CR>", { desc = "File history" })
set("n", "<leader>gq", "<cmd>DiffviewClose<CR>", { desc = "Close diffview" })
