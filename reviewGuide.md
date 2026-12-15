# Code Review Guide

How to review colleagues' PRs and Copilot-written code with this nvim setup.

## Keymaps

### Branch / PR review

| Keys          | Action                                                         |
| ------------- | -------------------------------------------------------------- |
| `<leader>gr`  | Diffview: branch vs `origin/master` (merge-base, `...`)        |
| `<leader>gR`  | Diffview: working tree (uncommitted changes)                   |
| `<leader>gH`  | Diffview: history of current file                              |
| `<leader>gq`  | Close diffview                                                 |
| `<leader>gD`  | Snacks picker: all hunks vs `origin/master`                    |
| `<leader>hB`  | Gitsigns: compare against merge-base of a branch (prompts)     |
| `<leader>h0`  | Gitsigns: reset base back to the index                         |
| `<leader>gB`  | Open current line/selection in Bitbucket (to comment)          |
| `<leader>gy`  | (visual) Yank `path:lines` + code block to clipboard           |
| `<leader>.`   | Scratch buffer for review notes                                |

### Hunks (gitsigns)

| Keys                        | Action                                  |
| --------------------------- | --------------------------------------- |
| `<leader>hn` / `<leader>hN` | Next / previous hunk                    |
| `<leader>hp` / `<leader>hi` | Preview hunk (float / inline)           |
| `<leader>hs` / `<leader>hr` | Stage / reset hunk (also visual ranges) |
| `<leader>hq` / `<leader>hQ` | Hunks of buffer / repo to quickfix      |
| `<leader>hb`                | Full blame for line                     |
| `<leader>tw` / `<leader>td` | Toggle word diff / deleted lines        |
| `ih`                        | Hunk text object (`vih`, `dih`, ...)    |

### Diffview panel (built-in defaults)

| Keys          | Action                                  |
| ------------- | --------------------------------------- |
| `<Tab>` / `<S-Tab>` | Next / previous file              |
| `-`           | Stage / unstage file (working tree view) |
| `gf`          | Open file in previous tab               |
| `<leader>e` / `<leader>b` | Focus / toggle file panel (diffview overrides in its buffers) |
| `g?`          | Show all diffview mappings              |
| `]c` / `[c`   | Next / previous change in a diff window |

## Workflow: reviewing a colleague's PR (Bitbucket)

1. `git fetch` and check out the branch (or use a worktree, below).
2. `<leader>gr` to get the file list and side-by-side diffs vs `origin/master`.
   - Target is `develop` or similar? Run `:DiffviewOpen origin/develop...HEAD`.
3. In each file use `]c` / `[c`. LSP works in the right-hand pane: `gd`, `grr`,
   `gI` to check callers and implementations.
4. For a whole-file view with signs: open the file, `<leader>hB` (enter base),
   then `<leader>hn` through hunks. `<leader>h0` when done.
5. Note issues in the scratch buffer (`<leader>.`) with `<leader>gy` references.
6. `<leader>gB` on the line to open it in Bitbucket and post the comment.

Worktree (keeps your own branch and build untouched; Roslyn will index a second copy):

```powershell
git fetch
git worktree add ..\sertica-review origin/<branch>
# ...review...
git worktree remove ..\sertica-review
```

## Workflow: reviewing Copilot-written code

1. **Checkpoint first.** Commit or stash before handing Copilot a task, so the
   diff contains only Copilot's changes.
2. **Run Copilot CLI in a Windows Terminal split** next to nvim. Buffers reload
   automatically when files change (`autoread` + `checktime`).
3. **Let Copilot critique itself first** in the CLI:
   - `/diff` to see what changed
   - `/review` for the code review agent
   - `/rubber-duck` for an independent critique
4. **Review hunk by hunk, using the index as "reviewed":**
   - `<leader>gR` (or `<leader>hn` in a buffer) to walk the changes
   - accept: `<leader>hs` (stage) / reject: `<leader>hr` (reset)
   - unstaged = not yet reviewed; `<leader>hQ` lists what is left
5. **Send feedback back:** select code, `<leader>gy`, paste into the CLI prompt.
   `Ctrl+G` in Copilot CLI opens the prompt in nvim (`COPILOT_EDITOR=nvim`).
6. Commit once everything is staged.

## Checklist for Copilot-written code

- [ ] Does it do what was asked, and nothing extra (unrelated refactors, renamed
      symbols, reformatted files)?
- [ ] Are there invented APIs, methods or config keys? `gd` on anything unfamiliar.
- [ ] Is error handling real, or swallowed / logged and ignored?
- [ ] Null / empty / boundary cases handled?
- [ ] Do the tests actually fail without the change, or just restate it?
- [ ] Are existing patterns in the area followed (naming, DI, mapping, upgrade
      files)?
- [ ] Are there leftover debug statements, TODOs, or commented-out code?
- [ ] Are there secrets, hard-coded paths, or environment-specific values?

## Terminal tools

- `git diff`, `git log -p`, `git show` are paged through **delta**.
- **lazygit** (`<leader>gg`, v0.67): to use delta there too, add to
  `%LOCALAPPDATA%\lazygit\config.yml` (or press `e` in the Status panel):

  ```yaml
  git:
    diffRenderers:
      - command: delta --{{colorScheme}} --paging=never
  ```

## Diff settings

Set in `lua/config/options.lua`:

```lua
o.diffopt = "internal,filler,closeoff,indent-heuristic,algorithm:histogram,linematch:60,inline:word"
```

- `algorithm:histogram`: produces cleaner hunks when code is moved around
- `linematch:60`: lines up changed lines inside a hunk
- `inline:word`: highlights the changed words, not just the whole line
