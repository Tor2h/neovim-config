-- Native completion (0.12+): LSP auto-completion via vim.lsp.completion, snippets via
-- mini.snippets (friendly-snippets as source) served through its in-process LSP server.
vim.pack.add({ "https://github.com/rafamadriz/friendly-snippets" })
vim.pack.add({ "https://github.com/echasnovski/mini.snippets" })

local o = vim.o

o.completeopt = "menuone,noselect,fuzzy"
o.pumborder = "rounded"
o.pumheight = 15
o.shortmess = o.shortmess .. "c" -- no "match 1 of N" messages

-- Snippets -------------------------------------------------------------------
local snippets = require("mini.snippets")
local html = { "html/**/*.json", "**/html.json" }

snippets.setup({
	snippets = {
		snippets.gen_loader.from_lang({
			-- Map tree-sitter language names to friendly-snippets file names.
			lang_patterns = {
				c_sharp = { "csharp/**/*.json", "**/csharp.json" },
				angular = vim.list_extend({ "frameworks/angular/html.json" }, html),
				htmlangular = vim.list_extend({ "frameworks/angular/html.json" }, html),
				markdown_inline = { "**/markdown.json" },
				tsx = { "**/typescript.json", "**/react-ts.json" },
			},
		}),
	},
	-- Jumping/stopping is handled by vim.snippet (see <Tab>/<S-Tab> below).
	mappings = { expand = "<C-j>", jump_next = "", jump_prev = "", stop = "" },
	expand = {
		insert = function(snippet)
			return vim.snippet.expand(snippet.body)
		end,
	},
})

-- Let built-in fuzzy matching filter snippets instead of prefix matching at cursor.
snippets.start_lsp_server({ match = false })

-- LSP completion ---------------------------------------------------------------
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("plugins.completion", { clear = true }),
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if not client or not client:supports_method("textDocument/completion") then
			return
		end

		-- Drop word characters from server trigger characters (Roslyn declares all letters):
		-- each trigger cancels the in-flight request, so a slow server never answers while
		-- typing a word, and Roslyn returns nothing for mid-word triggers. Words are
		-- requested once at their start instead (below) and filtered locally as you type.
		local provider = client.server_capabilities.completionProvider
		if provider and provider.triggerCharacters then
			provider.triggerCharacters = vim.tbl_filter(function(c)
				return not c:match("^[%w_]$")
			end, provider.triggerCharacters)
		end

		vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })

		if not vim.b[args.buf].completion_word_trigger then
			vim.b[args.buf].completion_word_trigger = true
			vim.api.nvim_create_autocmd("InsertCharPre", {
				group = vim.api.nvim_create_augroup("plugins.completion.word." .. args.buf, { clear = true }),
				buf = args.buf,
				callback = function()
					if vim.fn.pumvisible() == 1 or vim.fn.match(vim.v.char, [[\k]]) == -1 then
						return
					end
					local col = vim.fn.col(".")
					local prev = col > 1 and vim.fn.getline("."):sub(col - 1, col - 1) or ""
					if prev ~= "" and vim.fn.match(prev, [[\k]]) ~= -1 then
						return
					end
					vim.schedule(vim.lsp.completion.get)
				end,
			})
		end
	end,
})

vim.keymap.set("i", "<C-Space>", function()
	vim.lsp.completion.get()
end, { desc = "Trigger completion" })

-- vim-dadbod-completion via 'autocomplete' + omnifunc (not an LSP source).
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("plugins.completion.sql", { clear = true }),
	pattern = { "sql", "mysql", "plsql" },
	callback = function(args)
		vim.bo[args.buf].omnifunc = "vim_dadbod_completion#omni"
		vim.bo[args.buf].complete = "o,."
		vim.bo[args.buf].autocomplete = true
	end,
})

-- Keymaps ----------------------------------------------------------------------
local function keys(s)
	return vim.api.nvim_replace_termcodes(s, true, false, true)
end

vim.keymap.set({ "i", "s" }, "<Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-n>"
	elseif vim.snippet.active({ direction = 1 }) then
		return "<Cmd>lua vim.snippet.jump(1)<CR>"
	end
	return vim.fn.mode() == "i" and "<Plug>(Tabout)" or "<Tab>"
end, { expr = true, remap = true, desc = "Next completion / snippet jump / tabout" })

vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-p>"
	elseif vim.snippet.active({ direction = -1 }) then
		return "<Cmd>lua vim.snippet.jump(-1)<CR>"
	end
	return vim.fn.mode() == "i" and "<Plug>(TaboutBack)" or "<S-Tab>"
end, { expr = true, remap = true, desc = "Prev completion / snippet jump / tabout back" })

-- Accept only when an item is selected; otherwise newline (with mini.pairs).
vim.keymap.set("i", "<CR>", function()
	if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
		return keys("<C-y>")
	end
	return require("mini.pairs").cr()
end, { expr = true, replace_keycodes = false, desc = "Accept completion / newline" })

-- Command-line autocompletion (0.12+) ----------------------------------------
o.wildmode = "noselect:lastused,full"
o.wildoptions = "pum"
vim.api.nvim_create_autocmd("CmdlineChanged", {
	group = vim.api.nvim_create_augroup("plugins.completion.cmdline", { clear = true }),
	pattern = { ":", "/", "?" },
	callback = function()
		vim.fn.wildtrigger()
	end,
})

-- Highlights (borderless-looking menu like the previous blink setup) -----------
local function set_completion_highlights()
	vim.api.nvim_set_hl(0, "Pmenu", { link = "Normal" })
	vim.api.nvim_set_hl(0, "PmenuBorder", { link = "Normal" })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("plugins.completion.highlights", { clear = true }),
	callback = set_completion_highlights,
})

set_completion_highlights()
