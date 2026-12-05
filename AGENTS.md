# AGENTS.md

macOS(Apple Silicon, `/opt/homebrew`)와 Linux/WSL 개발 환경을 구성하는 개인 dotfiles 저장소다.
전체 설치 흐름과 구성도는 [README.md](README.md)에 있다.

## 작업별 시작 위치

| 작업 | 처음 볼 곳 |
|------|------------|
| 초기 설치 흐름과 OS 분기 변경 | [bootstrap.sh](bootstrap.sh) |
| macOS 패키지·cask·App Store 앱·VS Code 확장 변경 | [Brewfile](Brewfile) (서드파티 tap 추가 시 [bootstrap.sh](bootstrap.sh)의 `brew trust --tap`도 함께 갱신) |
| macOS 시스템 설정 변경 | [macos.sh](macos.sh) |
| 셸 환경, 별칭, 에이전트 CLI 래퍼 변경 | [bin/.zshrc](bin/.zshrc) |
| Git, tmux, Vim, IdeaVim, Powerlevel10k 설정 변경 | [bin/](bin/) (파일을 추가하면 [bootstrap.sh](bootstrap.sh)의 심볼릭 링크 목록에도 추가) |
| LazyVim 설정과 플러그인 버전 변경 | [nvim/](nvim/) |
| Claude Code 설정과 슬래시 명령 변경 | [claude/](claude/) |
| 에이전트 플러그인 동기화 방식 변경 | [sync-agent-plugins.sh](sync-agent-plugins.sh)와 [bin/.zshrc](bin/.zshrc)의 `agy`·`claude`·`codex` 래퍼 |
| 앱별 설정과 폰트 변경 | [ghostty/config](ghostty/config), [vscode/settings.json](vscode/settings.json), [lazygit/config.yml](lazygit/config.yml), [fonts/](fonts/) |

## 지켜야 할 규칙

- **이 저장소는 공개 저장소다.**
  SSH 키, `~/.ssh/config`, 클라우드 인증 정보, API 토큰 같은 비밀 정보와 기기 전용 설정은 커밋하지 않고 [README.md](README.md)의 수동 설정 목록에 적는다.
- 셸 스크립트는 bash 전용 문법을 쓰지 않고 POSIX `sh`(`#!/bin/sh`)로 작성한다.
- 스크립트는 현재 작업 디렉터리에 의존하지 않고 `DOTFILES="$HOME/dotfiles"` 기준 절대 경로를 사용한다.
- `bootstrap.sh`는 `set -e`로 실행되므로 두 번째 실행에서 0이 아닌 종료 코드를 낼 수 있는 명령은 `|| true`로 가드한다.
- `macos.sh`의 설정은 기존 섹션에 묶고 여러 번 실행해도 같은 결과가 되도록 유지한다.
- `fonts/`에 폰트 파일을 추가하면 `bootstrap.sh`가 자동으로 `~/Library/Fonts`에 복사한다.
- 주석은 코드만 읽어서는 알 수 없는 이유·외부 제약·분기 우선순위만 한국어 한다체로 한 줄에 한 문장씩 적는다.
  `echo` 출력은 영어로 유지하고, `macos.sh`의 섹션 배너는 한글 전각 폭을 계산해 닫는 `#`을 정렬한다.
- 커밋은 사용자가 요청했을 때만 수행한다.

## 주의할 제약

- `bin/` 아래 파일과 `claude/`, `nvim/`, 앱 설정 파일은 `$HOME`에 심볼릭 링크로 연결돼 있다.
  저장소 파일을 수정하면 실행 환경에 바로 반영되고, 앱이 바꾼 설정도 저장소 diff로 나타난다.
- `bin/.zshrc`는 셸 시작 시 `tmux`를 자동 실행하므로 스크립트 안에서 `~/.zshrc`를 `source`하면 멈춘다.
- `nvim/lazy-lock.json`은 `:Lazy update`나 `:Lazy sync`를 실행하면 `lazy.nvim`이 다시 쓴다.
  플러그인 버전을 기기 간에 고정하므로 해당 diff는 그대로 커밋한다.
- `claude/settings.json`은 Claude Code(`/config`, 플러그인 설치 등)가 직접 수정한다.
  diff를 검토해 `feedbackSurveyState` 같은 임시 키는 제외한다.

## 검증

별도 테스트 스위트는 없으므로 문법 검사와 실행으로 변경을 확인한다.

- 스크립트 문법 검사: `sh -n bootstrap.sh && sh -n macos.sh && sh -n sync-agent-plugins.sh && zsh -n bin/.zshrc`
- `Brewfile` 확인(macOS): `brew bundle list --file=Brewfile`
- Neovim 설정 로드 확인: `nvim --headless +q`
