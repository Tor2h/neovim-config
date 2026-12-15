local set = vim.keymap.set
local k = vim.keycode
local opts = { noremap = true, silent = true }

set("v", "J", ":m '>+1<CR>gv=gv")
set("v", "K", ":m '<-2<CR>gv=gv")

set("v", "<", "<gv", { desc = "Indent left and reselect" })
set("v", ">", ">gv", { desc = "Indent right and reselect" })
set("i", "jk", "<Esc>")

set("n", "<C-d>", "<C-d>zz")
set("n", "<C-u>", "<C-u>zz")
set("n", "n", "nzzzv")
set("n", "N", "Nzzzv")

set("x", "<leader>p", '"_dP')

set("n", "<leader>y", '"+y')
set("v", "<leader>y", '"+y')

set("v", "<leader>d", '"_d')
set("n", "<leader>d", '"_d')

set("v", "<leader>c", '"_c')
set("n", "<leader>c", '"_c')

set("n", "<leader>i", "<C-]>", opts)

set("n", "<c-j>", "<c-w><c-j>")
set("n", "<c-k>", "<c-w><c-k>")
set("n", "<c-l>", "<c-w><c-l>")
set("n", "<c-h>", "<c-w><c-h>")

set("n", "<leader>w", ":wa<CR>")

set("n", "<c-w>n", "<c-w>10<")
set("n", "<c-w>m", "<c-w>10>")

set("n", "<leader>te", ":tabedit<CR>", opts)
set("n", "H", "^", opts)
set("n", "L", "$", opts)

set("n", "<left>", "gT")
set("n", "<right>", "gt")

set("n", "<leader>uw", ":set wrap!<CR>", opts)

set("x", "<leader>gy", function()
	local s, e = vim.fn.line("v"), vim.fn.line(".")
	if s > e then
		s, e = e, s
	end
	local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
	local code = table.concat(vim.api.nvim_buf_get_lines(0, s - 1, e, false), "\n")
	vim.fn.setreg("+", ("%s:%d-%d\n```%s\n%s\n```"):format(path, s, e, vim.bo.filetype, code))
	vim.notify(("Yanked %s:%d-%d"):format(path, s, e))
end, { desc = "Yank code reference (path:lines + code)" })

set("n", "<leader>x", function()
	vim.diagnostic.open_float({ border = "rounded" })
end, { desc = "Error diagnostic" })

set("n", "<leader>ge", function()
	vim.diagnostic.jump({ count = 1, float = { border = "rounded" } })
end, { desc = "Next Error" })

set("n", "<leader>gE", function()
	vim.diagnostic.jump({ count = -1, float = { border = "rounded" } })
end, { desc = "Previous Error" })

set("n", "<CR>", function()
	---@diagnostic disable-next-line: undefined-field
	if vim.v.hlsearch == 1 then
		vim.cmd.nohl()
		return ""
	else
		return k("<CR>")
	end
end, { expr = true })
