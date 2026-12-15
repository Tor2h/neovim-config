-- Statusline highlight groups
local pms = vim.api.nvim_get_hl(0, { name = "PmenuSel", link = false })
local vis = vim.api.nvim_get_hl(0, { name = "Visual", link = false })

vim.api.nvim_set_hl(0, "StlMode", {
    fg = pms.fg,
    bg = vis.bg,
})

local modes = {
    n = "NORMAL",
    i = "INSERT",
    v = "VISUAL",
    V = "V-LINE",
    ["\22"] = "V-BLOCK",
    c = "COMMAND",
    t = "TERMINAL",
    R = "REPLACE",
    s = "SELECT",
    S = "S-LINE",
    ["\19"] = "S-BLOCK",
}

function _G._statusline()
    local mode = modes[vim.fn.mode()] or vim.fn.mode():upper()
    local path = vim.fn.pathshorten(vim.fn.expand("%:~:."))
    local modified = vim.bo.modified and " ● " or ""
    -- Formatted via `status.format` in vim.diagnostic.config (config/lsp.lua).
    local diag = vim.diagnostic.status()
    local progress = vim.ui.progress_status()

    return table.concat({
        "%#StlMode# ",
        mode,
        " %* ",
        path,
        modified,
        "%=",
        progress ~= "" and (progress .. " ") or "",
        diag ~= "" and (diag .. " ") or "",
        vim.bo.filetype,
        " %l:%c",
    })
end

vim.api.nvim_create_autocmd("Progress", {
    group = vim.api.nvim_create_augroup("plugins.statusline", { clear = true }),
    callback = function()
        vim.cmd.redrawstatus()
    end,
})

vim.o.statusline = "%!v:lua._statusline()"
