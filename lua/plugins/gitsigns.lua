vim.pack.add({ 'https://github.com/lewis6991/gitsigns.nvim' })

require("gitsigns").setup({
  signs = {
    add          = { text = "▎" },
    change       = { text = "▎" },
    delete       = { text = "_" },
    topdelete    = { text = "" },
    changedelete = { text = "▎" },
    untracked    = { text = "▎" },
  },
  on_attach = function(bufnr)
    local gitsigns = require("gitsigns")

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    map("n", "<leader>hn", function()
      if vim.wo.diff then
        vim.cmd.normal({ "<leader>hn", bang = true })
      else
        gitsigns.nav_hunk("next")
      end
    end, { desc = "Git next hunk" })

    map("n", "<leader>hN", function()
      if vim.wo.diff then
        vim.cmd.normal({ "<leader>hN", bang = true })
      else
        gitsigns.nav_hunk("prev")
      end
    end, { desc = "Git previous hunk" })

    map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Stage hunk" })
    map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Reset hunk" })

    map("v", "<leader>hs", function()
      gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "Stage hunk" })

    map("v", "<leader>hr", function()
      gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "Reset hunk" })

    map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "Stage buffer" })
    map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "Reset buffer" })
    map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "Preview hunk" })
    map("n", "<leader>hi", gitsigns.preview_hunk_inline, { desc = "Preview hunk inline" })

    map("n", "<leader>hb", function()
      gitsigns.blame_line({ full = true })
    end, { desc = "Hover blame" })

    map("n", "<leader>hd", gitsigns.diffthis, { desc = "Diff" })

    map("n", "<leader>hD", function()
      gitsigns.diffthis("~")
    end, { desc = "Diff inline" })

    map("n", "<leader>hQ", function()
      gitsigns.setqflist("all")
    end, { desc = "Diff list" })
    map("n", "<leader>hq", gitsigns.setqflist, { desc = "Diff list" })

    map("n", "<leader>tb", gitsigns.toggle_current_line_blame, { desc = "Toggle blame on line" })
    map("n", "<leader>td", gitsigns.toggle_deleted, { desc = "Toggle deleted" })
    map("n", "<leader>tw", gitsigns.toggle_word_diff, { desc = "Toggle word diff" })

    map("n", "<leader>hB", function()
      vim.ui.input({ prompt = "Review base: ", default = "origin/master" }, function(base)
        if not base or base == "" then
          return
        end
        local result = vim.system({ "git", "merge-base", base, "HEAD" }, { text = true }):wait()
        if result.code ~= 0 then
          vim.notify("git merge-base failed: " .. (result.stderr or ""), vim.log.levels.ERROR)
          return
        end
        gitsigns.change_base(vim.trim(result.stdout), true)
      end)
    end, { desc = "Review against base (merge-base)" })
    map("n", "<leader>h0", function()
      gitsigns.reset_base(true)
    end, { desc = "Reset review base" })

    map({ "o", "x" }, "ih", gitsigns.select_hunk)
  end,
})
