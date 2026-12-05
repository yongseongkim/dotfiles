# dotfiles

Personal macOS (Apple Silicon) and WSL/Linux setup — shell, vim/neovim,
Claude/agent plugins, and (on macOS) Homebrew packages, fonts, and system
preferences, all driven by `bootstrap.sh`.

## Setup

1. Sign in to the App Store app. The Brewfile installs App Store apps with
   `mas`, which can't sign in for you; without it `brew bundle` fails and
   bootstrap stops (sign in and re-run).
2. Clone this repo to `~/dotfiles` (bootstrap prompts to install the Xcode
   Command Line Tools if they're missing).
3. Run it:
   ```sh
   ~/dotfiles/bootstrap.sh
   ```
4. Log out and back in, so the keyboard settings (Caps Lock → Control, input
   sources) apply. Then open a new terminal to load the shell. Ghostty picks
   up its symlinked config automatically.

## What bootstrap does

- On macOS: installs Homebrew packages, casks, App Store apps, and VS Code
  extensions from [`Brewfile`](Brewfile), fonts into `~/Library/Fonts`,
  Rust via rustup, and macOS preferences via [`macos.sh`](macos.sh).
- On Linux/WSL: installs `mise`, `starship`, `neovim` (official release tarball
  into `~/.local`), and `powerlevel10k` (oh-my-zsh custom theme), creates
  `~/.gitconfig.local` with `credential.helper = store`, and links `lazygit`
  to `~/.config/lazygit`.
- On both: installs oh-my-zsh, Claude Code (with `cship`), Antigravity CLI
  (`agy`), and Node 24 + Python 3.15 via `mise`; symlinks [`bin/`](bin) dotfiles
  into `$HOME`, [`claude/`](claude) into `~/.claude`, and [`nvim/`](nvim) to
  `~/.config/nvim`; installs vim-plug and syncs
  [`yongseongkim/agent-plugins`](https://github.com/yongseongkim/agent-plugins)
  via [`sync-agent-plugins.sh`](sync-agent-plugins.sh).

## Manual steps (not in this public repo)

- SSH keys and `~/.ssh/config` (e.g. the `homelab` host).
- Raycast: import settings via Raycast → Settings → Advanced → Import.
- Apps with no cask: Pencil (pencil.dev).

## Layout

| Path           | Purpose                                            |
|----------------|----------------------------------------------------|
| `bootstrap.sh` | One-shot machine setup.                            |
| `macos.sh`     | macOS defaults (keyboard, trackpad, dock, Finder, typing). |
| `sync-agent-plugins.sh` | Syncs `~/agent-plugins` to `agy`, Claude Code, and Codex. |
| `Brewfile`     | Homebrew formulae, casks, App Store apps, VS Code extensions. |
| `nvim/`        | LazyVim config → `~/.config/nvim`.                 |
| `ghostty/`     | Ghostty config → `~/.config/ghostty`.              |
| `vscode/`      | VS Code user settings.                             |
| `lazygit/`     | lazygit config.                                    |
| `claude/`      | Claude Code settings + slash commands → `~/.claude`. |
| `fonts/`       | Vendored fonts.                                    |
| `bin/`         | Dotfiles symlinked into `$HOME`.                   |

For agent/automation guidance, see [`AGENTS.md`](AGENTS.md).
