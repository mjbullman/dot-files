<h3 align="center">
  <img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/logos/exports/1544x1544_circle.png" width="100" alt="Catppuccin logo"/><br/>
  <img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/misc/transparent.png" height="30" width="0px"/>
  dotfiles
  <img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/misc/transparent.png" height="30" width="0px"/>
</h3>

<p align="center">
  <i>A terminal-first development environment for macOS and Linux, soaked in Catppuccin Mocha.</i>
</p>

<p align="center">
  <a href="https://github.com/mjbullman/dot-files/commits"><img src="https://img.shields.io/github/last-commit/mjbullman/dot-files?style=for-the-badge&labelColor=1e1e2e&color=cba6f7" alt="Last commit"/></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/mjbullman/dot-files?style=for-the-badge&labelColor=1e1e2e&color=a6e3a1" alt="License"/></a>
  <img src="https://img.shields.io/badge/os-macOS%20%7C%20Linux-89b4fa?style=for-the-badge&labelColor=1e1e2e" alt="macOS | Linux"/>
  <img src="https://img.shields.io/badge/theme-mocha-fab387?style=for-the-badge&labelColor=1e1e2e" alt="Catppuccin Mocha"/>
</p>

<p align="center">
  <a href="#-the-stack">Stack</a>
  &nbsp;·&nbsp;
  <a href="#-install">Install</a>
  &nbsp;·&nbsp;
  <a href="#-dev-environment">Dev environment</a>
  &nbsp;·&nbsp;
  <a href="#-layout">Layout</a>
</p>

&nbsp;

## 🧰 The Stack

| | Tool | Role | Config |
| :-: | --- | --- | --- |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=neovim&logoColor=a6e3a1" height="20"/> | [Neovim](https://neovim.io/) | Editor: lazy.nvim, built-in LSP, Blink completion | `neovim/` |
| 🪟 | [Herdr](https://herdr.dev/tui/docs/) | Multiplexer behind the dev environment | `herdr/` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=tmux&logoColor=a6e3a1" height="20"/> | [Tmux](https://github.com/tmux/tmux/wiki) | Multiplexer, `Ctrl+A` prefix, TPM plugins | `tmux/` |
| 👻 | [Ghostty](https://ghostty.org/) | Terminal | `ghostty/` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=zsh&logoColor=f5c2e7" height="20"/> | Zsh + [Oh My Zsh](https://ohmyz.sh/) | Shell, with per-OS profiles and aliases | `zsh/` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=starship&logoColor=f5c2e7" height="20"/> | [Starship](https://starship.rs/) | Prompt | `starship/` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=git&logoColor=fab387" height="20"/> | [lazygit](https://github.com/jesseduffield/lazygit) | Git TUI | `lazygit/` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=docker&logoColor=89b4fa" height="20"/> | [lazydocker](https://github.com/jesseduffield/lazydocker) | Docker TUI | `lazydocker/` |
| 🤖 | [opencode](https://opencode.ai/) | AI coding agent | `opencode/` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=git&logoColor=fab387" height="20"/> | Git | Shared config; identity kept local | `git/` |

&nbsp;

## 📦 Install

Install the tools you want from the stack first: the installer links their configs but does not install the tools themselves.

```bash
git clone https://github.com/mjbullman/dot-files.git ~/.dotfiles
~/.dotfiles/scripts/install_dotfiles.sh
```

The installer detects macOS or Linux, symlinks the configs into place, and installs Oh My Zsh (with its plugins) and TPM. Because the configs are symlinks, changes you make through the tools land straight back in this repo. It expects the repo at `~/.dotfiles`.

If Claude Code is installed, it also clones my private Claude Code config and runs its installer. Without access, that step is skipped.

> [!NOTE]
> On first run it asks for your Git name and email and writes them to `~/.gitconfig.local`, which is never committed.

> [!WARNING]
> If `~/.config/nvim` is a real directory, the installer **deletes** it before linking `neovim/` in its place. Back it up first.

&nbsp;

## 💻 Dev Environment

A ready-made workspace for any repo. Needs Herdr, `jq`, Neovim, Claude Code and lazygit.

```bash
cd ~/some-repo && hdev
```

Opens the repo as a workspace in a Herdr session named `Personal`, with one tab each for:

&nbsp;&nbsp;**Neovim** &nbsp;·&nbsp; **Claude Code** &nbsp;·&nbsp; **lazygit**

> [!TIP]
> Run it again to re-attach to the running session.

&nbsp;

## 📁 Layout

```text
.dotfiles
├── neovim/                 → ~/.config/nvim
│   ├── init.lua
│   ├── lsp/                  per-server LSP settings
│   └── lua/
│       ├── core/             options, keymaps, lazy bootstrap
│       ├── plugins/          plugin specs
│       ├── config/           plugin setup
│       └── disabled/         parked plugins
├── zsh/                    → ~/.zshrc  ~/.zprofile*  ~/.zsh_aliases*
├── git/                    → ~/.gitconfig
├── tmux/                   → ~/.tmux.conf
├── herdr/                  → ~/.config/herdr
├── ghostty/                → ~/.config/ghostty
├── starship/               → ~/.config/starship.toml
├── lazygit/                → ~/.config/lazygit
├── lazydocker/             → ~/.config/lazydocker
├── opencode/               → ~/.config/opencode
└── scripts/
    ├── install_dotfiles.sh
    └── hdev.sh             → ~/.local/bin/hdev
```

&nbsp;

<p align="center">
  <img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/footers/gray0_ctp_on_line.svg?sanitize=true" alt="Catppuccin footer"/>
</p>

<p align="center">
  <sub>Released under the <a href="LICENSE">MIT License</a> · Themed with <a href="https://github.com/catppuccin/catppuccin">Catppuccin</a></sub>
</p>
