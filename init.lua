vim.loader.enable()

-- Skip unused built-in plugins (each is a file read + scan on a slow-IO machine).
for _, p in ipairs({ "gzip", "tarPlugin", "zipPlugin", "tohtml", "tutor", "rplugin", "spellfile_plugin" }) do
	vim.g["loaded_" .. p] = 1
end
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

require("config.data_path").setup()

require("plugins.auto-session")
require("config.autocmd")
require("config.globals")
require("config.keymap")
require("config.lsp")
require("plugins.which-key")
require("plugins.roslyn")
require("plugins.kanagawa")
require("plugins.nvim-treesitter")
require("plugins.snacks")
require("plugins.oil")
require("config.options")
require("plugins.auto-tag")

require("plugins.statusline")
require("plugins.mini")
require("plugins.yanky")
require("plugins.db")
require("plugins.gitsigns")
require("plugins.global-note")
require("plugins.harpoon")
require("plugins.highlight-colors")
require("plugins.render-markdown")
require("plugins.format-lint")
require("plugins.completion")
require("plugins.undotree")
require("plugins.trouble")
require("plugins.chainsaw")
