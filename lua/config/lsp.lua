vim.lsp.enable({
	"angularls",
	"vscode-css-language-server",
	"vscode-json-language-server",
	"lua_ls",
	"marksman",
	"nixd",
	"rust_analyzer",
	"vscode-html-language-server",
	"svelte",
	"taplo",
	"tinymist",
	"ts_ls",
	"clangd",
	"pylsp",
})

local severity = vim.diagnostic.severity
local status_icons = {
	{ severity.ERROR, "\u{ea87} ", "DiagnosticError" },
	{ severity.WARN, "\u{ea6c} ", "DiagnosticWarn" },
	{ severity.INFO, "\u{ea74} ", "DiagnosticInfo" },
	{ severity.HINT, "\u{ea61} ", "DiagnosticHint" },
}

vim.diagnostic.config({
	virtual_text = { prefix = "●" },
	underline = true,
	signs = false,
	update_in_insert = false,
	float = { source = true },
	-- Used by vim.diagnostic.status() in the statusline.
	status = {
		format = function(counts)
			local parts = {}
			for _, s in ipairs(status_icons) do
				local count = counts[s[1]]
				if count then
					table.insert(parts, ("%%#%s#%s%d%%*"):format(s[3], s[2], count))
				end
			end
			return table.concat(parts, " ")
		end,
	},
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("my.lsp", { clear = true }),
	callback = function(args)
		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
		local buf = args.buf

		if client.name == "roslyn" then
			-- roslyn.nvim triggers explicit textDocument/diagnostic refreshes.
			-- Disable Neovim's automatic pull loop to avoid duplicate diagnostics.
			client.server_capabilities.diagnosticProvider = nil
		end

		if vim.bo[buf].filetype == "cs" then
			client.server_capabilities.documentFormattingProvider = true
			client.server_capabilities.documentRangeFormattingProvider = true
		end

		if client:supports_method("textDocument/implementation") then
			vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { buf = buf, desc = "Go to implementation" })
		end

		-- Edit matching HTML/JSX tags together.
		if client:supports_method("textDocument/linkedEditingRange") then
			vim.lsp.linked_editing_range.enable(true, { client_id = client.id })
		end

		-- Run with `grx`.
		if client:supports_method("textDocument/codeLens") then
			vim.lsp.codelens.enable(true, { bufnr = buf, client_id = client.id })
		end

		-- Prefer LSP folding ranges over tree-sitter when available.
		if client:supports_method("textDocument/foldingRange") then
			local win = vim.fn.bufwinid(buf)
			if win ~= -1 then
				vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
			end
		end
	end,
})
