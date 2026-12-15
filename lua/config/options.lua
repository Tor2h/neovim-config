local global = vim.g
local o = vim.opt
local is_windows_terminal = vim.env.WT_SESSION ~= nil and vim.env.WT_SESSION ~= ""

o.number = true
o.relativenumber = true
o.numberwidth = 4
o.showmode = false
-- o.showcmd = false
o.conceallevel = 2
o.concealcursor = "nc"

o.inccommand = "split"
o.smartcase = true
o.ignorecase = true

o.expandtab = true
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.smartindent = true

o.termguicolors = true

o.laststatus = 3
o.ruler = false
o.history = 100
o.smoothscroll = not is_windows_terminal

o.scrolloff = 10
o.signcolumn = "yes"
o.isfname:append("@-@")
o.fillchars = { eob = " " }
o.guifont = "Iosevka Nerd Font:h17"
global.neovide_title_background_color = "black"
global.neovide_hide_mouse_when_typing = true
global.neovide_refresh_rate = 60

global.python_host_skip_check = 1
global.python3_host_skip_check = 1

o.winborder = "rounded"
o.updatetime = 50
o.sessionoptions = "blank,buffers,curdir,help,tabpages,winsize,winpos,terminal"
-- Diagnostic config lives in config/lsp.lua.

o.diffopt = "internal,filler,closeoff,indent-heuristic,algorithm:histogram,linematch:60,inline:word"
o.autoread = true

o.swapfile = false
o.backup = false
o.undofile = false
-- ui2 cmdline height / msg timeout moved to 'messagesopt' in 0.13.
o.messagesopt:append({ "maxheight:50", "timeout:4000" })
require('vim._core.ui2').enable({
  enable = true, -- Experimental. Replaces snacks' notifier for messages.
  msg = {        -- Options related to the message module.
    ---@type 'cmd'|'msg' Default message target, either in the
    ---cmdline or in a separate ephemeral message window.
    ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
    ---or table mapping |ui-messages| kinds and triggers to a target.
    targets = 'msg',
    dialog = {        -- Options related to dialog window.
      height = 0.5,   -- Maximum height.
    },
    msg = {           -- Options related to msg window.
      height = 0.5,   -- Maximum height.
    },
    pager = {         -- Options related to message window.
      height = 1,     -- Maximum height.
    },
  },
})
