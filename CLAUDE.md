# CLAUDE.md

Guidance for Claude Code working in this repository.

## Repository Overview

Personal dotfiles for a macOS/Unix development environment: Neovim (lazy.nvim), Herdr TUI (`herdr/`, [docs](https://herdr.dev/tui/docs/)), Tmux, Zsh (Oh My Zsh + Starship), Ghostty, plus lazygit, lazydocker and opencode configs. Each tool has its own top-level folder; `scripts/install_dotfiles.sh` symlinks the files inside into `$HOME` or `~/.config`. Everything uses the Catppuccin Mocha theme — match it when adding anything with colours.

**This repo is public.** Every tracked file stays generic: employer names, work repos and infrastructure details live in a private repo (work launchers included). Personal git identity lives in the untracked `~/.gitconfig.local`, which `git/.gitconfig` pulls in via `[include]` and the installer creates on first run.

Layout is discoverable by listing directories; only the non-obvious parts are documented below.

`scripts/hdev.sh` (installed as `~/.local/bin/hdev`) opens the current repo as a Herdr workspace with nvim/claude/lazygit tabs. A stopped session (e.g. after a reboot) is resumed, not rebuilt: Herdr restores the layout and Claude conversations, and hdev restarts the other programs.

## Neovim

`neovim/` is symlinked to `~/.config/nvim`. Entry point `init.lua` → `lua/core/` (options, keymaps, lazy bootstrap) → lazy.nvim auto-discovers `lua/plugins/`.

**Where things go:**
- `lua/plugins/*.lua` — plugin specs. Anything non-trivial delegates to a matching `lua/config/*.lua`.
- `lua/disabled/{plugins,config}/` — parked plugins. lazy.nvim only scans `lua/plugins/`, so these are inert without needing `enabled = false`.
- `neovim/lazy-lock.json` — pinned versions, and the **authoritative list of what is actually installed**. A plugin listed in a spec but absent here was never cloned.

**Verifying a change** — always do this rather than asserting it works:
```bash
nvim --headless +qa                                  # startup errors
nvim --headless "+lua print(vim.inspect(…))" +qa     # inspect runtime state
luac -p neovim/lua/config/<file>.lua                 # syntax only
```

### Formatting

conform.nvim formats on demand only (`<leader>lf`), never on save. **`neovim/.stylua.toml` is load-bearing** — StyLua's own defaults are tabs and double quotes, so without it a single `<leader>lf` rewrites any Lua file away from the repo's 4-space, single-quote style. It lives under `neovim/` rather than the repo root so it is still found when files are opened through the `~/.config/nvim` symlink.

### LSP

Built-in LSP (`vim.lsp.enable` / `vim.lsp.config`), **not** nvim-lspconfig. Global setup in `lua/config/lsp.lua` (Blink capabilities via `vim.lsp.config('*', …)`, diagnostics, inlay hints, LspAttach keymaps). Per-server files in `neovim/lsp/*.lua` are auto-loaded by name.

To add a server: add its name to the `vim.lsp.enable()` list in `lua/config/lsp.lua`, drop a `neovim/lsp/<server>.lua` if it needs options, install via `:Mason`. Keybindings apply automatically.

**Vue (hybrid mode)** — two servers cooperate; `vue_ls` does templates/styles, `vtsls` does TypeScript including `<script setup>`:
- `enableForWorkspaceTypeScriptVersions = true` is **required** when `autoUseWorkspaceTsdk = true`, or vtsls silently ignores the plugin `location` and TS can't find `@vue/typescript-plugin`.
- **Vue 3 only.** `@vue/typescript-plugin` dropped Vue 2 in v3.1 and Mason ships only that version, so Vue 2 files get templates and styles from `vue_ls` but no TypeScript. The only way back is pinning an old `vue-language-server` in Mason; repointing `location` in `lsp/vtsls.lua` finds nothing.
- vtsls `root_markers` are project files only (`tsconfig.json`, `jsconfig.json`, `package.json`), so it anchors to the frontend dir rather than the git root.
- `vue_ls.lua` implements the `tsserver/request` bridge in `on_init`. Mandatory in v3; standalone mode was removed.

**ESLint** (`lsp/eslint_ls.lua`) — two things that look like dead config but are not:
- `experimental.useFlatConfig = false` **must stay**. The server reads `settings.experimental.useFlatConfig` without a guard, so removing the table crashes `textDocument/diagnostic`. `false` selects the standard `eslint` entry point; flat config is detected off a separate top-level `useFlatConfig` that stays unset, so ESLint 9 works with this at `false`.
- It uses a `root_dir` function, not `root_markers`. Matching `.git` or a bare `package.json` started the server in every JS project, and one without ESLint installed then notified `Unable to find ESLint library` on every open. Declining to call `on_dir` is how a server opts out of starting. `package.json` only counts when it carries an `eslintConfig` block.

**Java** is outside the `vim.lsp.enable()` list — `nvim-jdtls` (`lua/config/jdtls.lua`) starts on the `java` filetype and depends on `nvim-dap`.

### snacks.nvim gotchas

**Most `enabled` flags do nothing.** Only 13 modules are gated by it (`snacks/init.lua`): `bigfile`, `image`, `quickfile`, `indent`, `explorer`, `words`, `dashboard`, `scroll`, `input`, `scope`, `picker` via event autocmds, plus `statuscolumn` and `notifier`. Every other module (`lazygit`, `gh`, `zen`, `scratch`, `profiler`, `rename`, `bufdelete`, …) is a lazy API loaded on first `Snacks.x()` call and **ignores the flag entirely**. To make one of those unavailable, leave it unbound and out of the config.

Animation is gated by `vim.g.snacks_animate`, not by the `animate` module flag.

### bufferline

`lua/config/bufferline.lua` hand-writes its highlight table from the Catppuccin palette, and `lua/config/catppuccin.lua` sets `bufferline = { enabled = false }` **on purpose**: the Catppuccin integration would overwrite these deliberate custom colours.

Buffer cycling uses `BufferLineCycleNext` / `BufferLineCyclePrev`. Bufferline sorts with `sort_by = 'insert_after_current'`, so `:bnext` / `:bprevious` jump somewhere other than the tab shown next to the current one.

## Tmux

- `allow-passthrough on` is **required** for snacks.image to draw through tmux into Ghostty.
- vim-tmux-navigator is **commented out**, so `Ctrl+h/j/k/l` does not cross between tmux panes and Neovim splits. The matching Neovim plugin has been removed entirely.

## Agent skills

### Issue tracker

GitHub Issues on `mjbullman/dot-files`, via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Domain docs

Single-context: one root `GLOSSARY.md` and `docs/adr/`, created when first needed. See `docs/agents/domain.md`.
