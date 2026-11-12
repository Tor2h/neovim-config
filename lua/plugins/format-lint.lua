vim.pack.add({
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/mfussenegger/nvim-lint",
})

-- Repos with no shared lint/format config: never touched by conform or nvim-lint.
local excluded_roots = {
	"c:/code/sertica/serticaweb/src/",
}

local function is_excluded(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr):gsub("\\", "/"):lower()
	for _, root in ipairs(excluded_roots) do
		if vim.startswith(name, root) then
			return true
		end
	end
	return false
end

-- Formatting (manual only, via <leader>j)
local conform = require("conform")
conform.setup({
	formatters_by_ft = {
		json = { "prettier" },
		jsonc = { "prettier" },
		markdown = { "prettier" },
		python = { "ruff_organize_imports", "ruff_format" },
		lua = { "stylua" },
	},
})

local function format()
	local bufnr = vim.api.nvim_get_current_buf()
	if is_excluded(bufnr) then
		vim.lsp.buf.format({ async = true })
		return
	end

	local opts = { async = true, lsp_format = "fallback" }
	local mode = vim.fn.mode()
	if mode == "v" or mode == "V" then
		local s, e = vim.fn.getpos("v"), vim.fn.getpos(".")
		if s[2] > e[2] then
			s, e = e, s
		end
		opts.range = {
			start = { s[2], 0 },
			["end"] = { e[2], vim.fn.col({ e[2], "$" }) - 1 },
		}
		vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
	end
	conform.format(opts)
end

vim.keymap.set({ "n", "v" }, "<leader>j", format, { desc = "Format" })

-- Linting
local lint = require("lint")
lint.linters_by_ft = {
	markdown = { "markdownlint-cli2" },
	python = { "ruff" },
}

-- Prose-friendly defaults: no line-length, inline-HTML or first-line-heading rules.
lint.linters["markdownlint-cli2"].args = {
	"--config",
	vim.fn.stdpath("config") .. "/markdownlint.jsonc",
	"-",
}

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("my.lint", { clear = true }),
	callback = function(args)
		if vim.bo[args.buf].buftype == "" and not is_excluded(args.buf) then
			lint.try_lint()
		end
	end,
})
