vim.pack.add({ 'https://github.com/echasnovski/mini.pairs' })
vim.pack.add({ 'https://github.com/echasnovski/mini.icons' })
vim.pack.add({ 'https://github.com/echasnovski/mini.ai' })
vim.pack.add({ 'https://github.com/echasnovski/mini.surround' })
vim.pack.add({ 'https://github.com/echasnovski/mini.jump' })

require("mini.pairs").setup({ version = false })

require("mini.icons").setup({ version = false })

-- Leave an/in/al/il to builtins: treesitter node select (0.12) and buffer/line (0.13).
require("mini.ai").setup({
	mappings = {
		around_next = "",
		inside_next = "",
		around_last = "",
		inside_last = "",
	},
})

require("mini.surround").setup({ version = false })

require("mini.jump").setup({ version = false })
