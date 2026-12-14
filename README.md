# dotfiles

macOS(Apple Silicon)와 WSL/Linux 개발 환경을 `bootstrap.sh` 하나로 구성하는 개인 dotfiles 저장소입니다.
셸, Vim/Neovim, 에이전트 플러그인, 런타임(`mise`), macOS 시스템 설정을 관리합니다.

```text
bootstrap.sh
 ├─ macOS ──▶ Xcode CLT, Homebrew(Brewfile), Ghostty·VS Code 설정, 폰트, rustup, macos.sh
 ├─ Linux ──▶ mise, starship, Neovim, win32yank.exe(WSL), powerlevel10k, ~/.gitconfig.local
 └─ 공통  ──▶ Claude Code(cship), agy, oh-my-zsh, vim-plug
              bin/·lazygit/·claude/·nvim/ 심볼릭 링크
              mise(Node 24, Python 3.15)
              sync-agent-plugins.sh ──▶ ~/agent-plugins ──▶ agy / Claude Code / Codex
```

## 설치

1. macOS에서는 먼저 App Store 앱에 로그인합니다.
   `Brewfile`이 App Store 앱을 설치할 때 쓰는 `mas`는 직접 로그인하지 못하므로, 로그인돼 있지 않으면 `brew bundle`이 실패해 `bootstrap.sh`가 멈춥니다.
2. 이 저장소를 `~/dotfiles`에 내려받습니다.
   ```sh
   git clone https://github.com/yongseongkim/dotfiles.git ~/dotfiles
   ```
3. `bootstrap.sh`를 실행합니다.
   macOS에서 Xcode Command Line Tools가 없으면 설치 대화 상자가 열리고 설치가 끝날 때까지 기다립니다.
   ```sh
   ~/dotfiles/bootstrap.sh
   ```
4. 설치가 끝나면 플랫폼에 맞게 후속 작업을 합니다.
   - macOS: Caps Lock → Control 매핑과 입력 소스 설정을 반영하려면 로그아웃 후 다시 로그인합니다.
     그다음 새 터미널을 열면 셸 설정이 적용되고, Ghostty는 심볼릭 링크된 설정을 바로 읽습니다.
   - WSL/Linux: 새 터미널을 열거나 `exec zsh`를 실행합니다.
     `cship`의 사용량 제한 모듈이 필요하면 `sudo apt install libsecret-tools`를 따로 설치합니다.

## 수동 설정

공개 저장소에 올리지 않는 항목은 기기마다 직접 설정합니다.

- SSH 키와 `~/.ssh/config`(예: `homelab` 호스트)를 배치합니다.
- 기기 전용 셸 설정(회사 서버 접속 명령 등)은 `~/.zshrc.local`에 두면 `~/.zshrc`가 읽습니다.
- macOS Raycast는 `Raycast → Settings → Advanced → Import`에서 설정을 불러옵니다.
- macOS에서 Homebrew cask가 없는 Pencil(`pencil.dev`)은 직접 설치합니다.

## 구성

| 경로 | 역할 |
|------|------|
| [bootstrap.sh](bootstrap.sh) | macOS와 Linux/WSL 초기 환경 구성 스크립트 |
| [macos.sh](macos.sh) | macOS 시스템 설정(화면, 키보드, 트랙패드, Dock, Finder, 입력) |
| [sync-agent-plugins.sh](sync-agent-plugins.sh) | `~/agent-plugins`를 `agy`, Claude Code, Codex에 동기화 |
| [Brewfile](Brewfile) | macOS용 Homebrew formula, cask, App Store 앱, VS Code 확장 목록 |
| [bin/](bin/) | `$HOME`에 심볼릭 링크하는 dotfiles(`.zshrc`, `.gitconfig`, `.tmux.conf`, `.vimrc`, `.p10k.zsh`, `.ideavimrc`) |
| [nvim/](nvim/) | LazyVim 설정(`~/.config/nvim`으로 심볼릭 링크) |
| [claude/](claude/) | Claude Code `settings.json`과 슬래시 명령(`~/.claude/`로 심볼릭 링크) |
| [lazygit/](lazygit/) | lazygit 설정(macOS는 `~/Library/Application Support/lazygit`, Linux는 `~/.config/lazygit`) |
| [ghostty/](ghostty/) | macOS Ghostty 설정(`~/.config/ghostty/config`) |
| [vscode/](vscode/) | macOS VS Code 사용자 설정(`~/Library/Application Support/Code/User/settings.json`) |
| [fonts/](fonts/) | macOS `~/Library/Fonts`로 복사하는 폰트 파일 |

에이전트 작업 안내는 [AGENTS.md](AGENTS.md)에 있습니다.
