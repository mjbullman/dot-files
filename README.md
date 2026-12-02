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
| 🪟 | Herdr | Multiplexer behind the dev environment | `herdr/` `herdr-app/` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=tmux&logoColor=a6e3a1" height="20"/> | [Tmux](https://github.com/tmux/tmux/wiki) | Multiplexer, `Ctrl+A` prefix, TPM plugins | `.tmux.conf` |
| 👻 | [Ghostty](https://ghostty.org/) | Terminal | `ghostty.config` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=zsh&logoColor=f5c2e7" height="20"/> | Zsh + [Oh My Zsh](https://ohmyz.sh/) | Shell, with per-OS profiles and aliases | `.zshrc` `.zprofile*` `.zsh_aliases*` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=starship&logoColor=f5c2e7" height="20"/> | [Starship](https://starship.rs/) | Prompt | `starship.toml` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=git&logoColor=fab387" height="20"/> | [lazygit](https://github.com/jesseduffield/lazygit) | Git TUI | `config.yml` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=docker&logoColor=89b4fa" height="20"/> | [lazydocker](https://github.com/jesseduffield/lazydocker) | Docker TUI | `lazydocker.yml` |
| 🤖 | [opencode](https://opencode.ai/) | AI coding agent | `opencode.jsonc` |
| <img src="https://img.shields.io/badge/-1e1e2e?style=flat-square&logo=git&logoColor=fab387" height="20"/> | Git | Shared config; identity kept local | `.gitconfig` |

&nbsp;

## 📦 Install

```bash
git clone https://github.com/mjbullman/dot-files.git ~/.dotfiles
~/.dotfiles/scripts/install_dotfiles.sh
```

The installer detects macOS or Linux, symlinks every config into place, and installs Oh My Zsh (with its plugins) and TPM. Because everything is a symlink, changes you make through the tools land straight back in this repo.

> [!NOTE]
> On first run it asks for your Git name and email and writes them to `~/.gitconfig.local`, which is never committed.

> [!WARNING]
> If `~/.config/nvim` is a real directory, the installer **deletes** it before linking `neovim/` in its place. Back it up first.

&nbsp;

## 💻 Dev Environment

```bash
cd ~/code/some-project
~/.dotfiles/scripts/dev_env.sh
```

Builds a Herdr session named `MJBDotFiles` in the current directory, with one tab each for:

&nbsp;&nbsp;**Neovim** &nbsp;·&nbsp; **Claude Code** &nbsp;·&nbsp; **lazygit**

> [!TIP]
> If the session is already running, the script re-attaches to it, whichever directory you run it from.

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
├── herdr/  herdr-app/      → ~/.config/herdr*
├── scripts/
│   ├── install_dotfiles.sh
│   └── dev_env.sh
├── .zshrc  .zprofile*  .zsh_aliases*
├── .tmux.conf  .gitconfig  starship.toml  ghostty.config
└── config.yml  lazydocker.yml  opencode.jsonc
```

&nbsp;

<p align="center">
  <img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/footers/gray0_ctp_on_line.svg?sanitize=true" alt="Catppuccin footer"/>
</p>

<p align="center">
  <sub>Released under the <a href="LICENSE">MIT License</a> · Themed with <a href="https://github.com/catppuccin/catppuccin">Catppuccin</a></sub>
</p>
