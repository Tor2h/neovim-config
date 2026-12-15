vim.pack.add({ 'https://github.com/chrisgrieser/nvim-chainsaw' })
local chainsaw = require("chainsaw")
chainsaw.setup({})
vim.keymap.set("n", "<leader>lg", chainsaw.variableLog, { desc = "Log variable" })
vim.pack.add({'https://github.com/abecodes/tabout.nvim'})
-- <Tab>/<S-Tab> are mapped in plugins/completion.lua and fall back to <Plug>(Tabout).
require("tabout").setup({ tabkey = "", backwards_tabkey = "" })
