#!/bin/sh

set -e

DOTFILES="$HOME/dotfiles"
OS="$(uname -s)"

mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

if [ "$OS" = "Darwin" ]; then
	# xcode-select --install은 설치 창만 띄우고 바로 끝나므로, 설치가 끝날 때까지 직접 기다린다.
	if ! xcode-select -p >/dev/null 2>&1; then
		xcode-select --install
		echo "Complete the Command Line Tools installation in the dialog..."
		until xcode-select -p >/dev/null 2>&1; do sleep 5; done
	fi

	if ! command -v brew >/dev/null 2>&1; then
		/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	fi

	# 방금 설치한 brew는 아직 이 셸의 PATH에 없다.
	if [ -x /opt/homebrew/bin/brew ]; then
		eval "$(/opt/homebrew/bin/brew shellenv)"
	elif [ -x /usr/local/bin/brew ]; then
		eval "$(/usr/local/bin/brew shellenv)"
	fi

	# xen0l/taps는 쓰지 않으므로, 이전 설치에서 남아 있으면 지운다.
	brew untap xen0l/taps >/dev/null 2>&1 || true
	# Homebrew 6부터는 trust하지 않은 서드파티 tap의 formula를 불러오지 않는다.
	if brew trust --help >/dev/null 2>&1; then
		brew trust --tap adembc/tap hashicorp/tap tw93/tap
	fi

	brew update
	brew bundle --file="$DOTFILES/Brewfile"
	brew cleanup
elif [ "$OS" = "Linux" ]; then
	if ! command -v mise >/dev/null 2>&1; then
		curl -fsSL https://mise.run | sh
	fi

	if ! command -v starship >/dev/null 2>&1; then
		curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
	fi

	# Linux 배포판 기본 저장소의 Neovim은 LazyVim 요구 버전보다 낮은 경우가 많아 공식 릴리스 바이너리를 받는다.
	if ! command -v nvim >/dev/null 2>&1; then
		case "$(uname -m)" in
			x86_64) nvim_arch="x86_64" ;;
			aarch64|arm64) nvim_arch="arm64" ;;
			*) nvim_arch="" ;;
		esac
		if [ -n "$nvim_arch" ]; then
			nvim_tmp="$(mktemp -d)"
			curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${nvim_arch}.tar.gz" -o "$nvim_tmp/nvim.tar.gz"
			rm -rf "$HOME/.local/opt/nvim"
			mkdir -p "$HOME/.local/opt/nvim"
			tar -xzf "$nvim_tmp/nvim.tar.gz" -C "$HOME/.local/opt/nvim" --strip-components=1
			ln -nfs "$HOME/.local/opt/nvim/bin/nvim" "$HOME/.local/bin/nvim"
			rm -rf "$nvim_tmp"
		fi
	fi

	# WSL의 tmux·Vim·Neovim이 clip.exe 대신 UTF-8 클립보드 복사에 쓰는 win32yank.exe를 설치한다.
	if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
		if [ ! -x "$HOME/.local/bin/win32yank.exe" ]; then
			(
				win32yank_tmp="$(mktemp -d)"
				trap 'rm -rf "$win32yank_tmp"' EXIT
				curl -fsSL "https://github.com/equalsraf/win32yank/releases/download/v0.1.1/win32yank-x64.zip" -o "$win32yank_tmp/win32yank.zip"
				if command -v unzip >/dev/null 2>&1; then
					unzip -oq "$win32yank_tmp/win32yank.zip" win32yank.exe -d "$win32yank_tmp"
				else
					python3 -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extract("win32yank.exe", sys.argv[2])' "$win32yank_tmp/win32yank.zip" "$win32yank_tmp"
				fi
				chmod +x "$win32yank_tmp/win32yank.exe"
				mv -f "$win32yank_tmp/win32yank.exe" "$HOME/.local/bin/win32yank.exe"
			)
		fi
	fi
fi

if [ ! -x "$HOME/.local/bin/claude" ]; then
	curl -fsSL https://claude.ai/install.sh | bash
fi

# agy 설치 스크립트가 ~/.zshrc에 절대 경로 PATH를 덧붙이므로, .zshrc 심볼릭 링크를 걸기 전에 설치한다.
if [ ! -x "$HOME/.local/bin/agy" ]; then
	curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

# RUNZSH=no가 없으면 설치 스크립트가 마지막에 zsh를 띄워서 bootstrap이 거기서 멈춘다.
if [ ! -d "$HOME/.oh-my-zsh" ]; then
	RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
		sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

if [ "$OS" = "Linux" ]; then
	p10k_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
	if [ ! -d "$p10k_dir" ]; then
		git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
	fi

	# bin/.gitconfig의 gh credential helper는 macOS 경로에 고정돼 있으므로, Linux/WSL에서는 ~/.gitconfig.local로 credential helper를 store로 덮어쓴다.
	if [ ! -e "$HOME/.gitconfig.local" ]; then
		cat <<'EOF' >"$HOME/.gitconfig.local"
[credential]
	helper = store
[credential "https://github.com"]
	helper =
	helper = store
[credential "https://gist.github.com"]
	helper =
	helper = store
EOF
	fi
fi

# 파일을 복사하지 않고 심볼릭 링크로 연결한다.
# 저장소에서 고친 내용이 바로 반영되고, 앱이 바꾼 설정도 저장소 diff로 확인할 수 있다.
ln -nfs "$DOTFILES/bin/.gitconfig"  "$HOME/.gitconfig"
ln -nfs "$DOTFILES/bin/.zshrc"      "$HOME/.zshrc"
ln -nfs "$DOTFILES/bin/.p10k.zsh"   "$HOME/.p10k.zsh"
ln -nfs "$DOTFILES/bin/.tmux.conf"  "$HOME/.tmux.conf"
ln -nfs "$DOTFILES/bin/.vimrc"      "$HOME/.vimrc"
ln -nfs "$DOTFILES/bin/.ideavimrc"  "$HOME/.ideavimrc"

if [ "$OS" = "Darwin" ]; then
	mkdir -p "$HOME/.config/ghostty"
	ln -nfs "$DOTFILES/ghostty/config" "$HOME/.config/ghostty/config"

	vscode_user="$HOME/Library/Application Support/Code/User"
	mkdir -p "$vscode_user"
	ln -nfs "$DOTFILES/vscode/settings.json" "$vscode_user/settings.json"

	lazygit_dir="$HOME/Library/Application Support/lazygit"
else
	lazygit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/lazygit"
fi
mkdir -p "$lazygit_dir"
ln -nfs "$DOTFILES/lazygit/config.yml" "$lazygit_dir/config.yml"

mkdir -p "$HOME/.claude"
ln -nfs "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json"
# 링크할 자리에 실제 디렉터리가 있으면 ln -nfs가 그 안에 링크를 만드므로 먼저 .bak으로 옮긴다.
if [ -e "$HOME/.claude/commands" ] && [ ! -L "$HOME/.claude/commands" ]; then
	mv "$HOME/.claude/commands" "$HOME/.claude/commands.bak"
fi
ln -nfs "$DOTFILES/claude/commands" "$HOME/.claude/commands"

# cship은 settings.json의 statusLine이 실행하는 Claude Code 상태 표시줄이다.
# 설치 스크립트는 settings.json에 statusLine이 이미 있으면 건드리지 않으므로, 링크를 건 뒤에 실행한다.
# Linux에서는 libsecret-tools 설치 여부를 묻는 프롬프트에서 멈추므로 n을 넘겨 건너뛴다.
if [ ! -x "$HOME/.local/bin/cship" ]; then
	cship_tmp="$(mktemp)"
	curl -fsSL https://cship.dev/install.sh -o "$cship_tmp"
	printf 'n\n' | bash "$cship_tmp"
	rm -f "$cship_tmp"
fi

# agy, Claude Code, Codex의 개인 플러그인을 한 번에 등록·설치한다.
# 이후에는 .zshrc의 각 CLI 래퍼가 ~/agent-plugins의 HEAD가 바뀔 때만 다시 동기화한다.
sh "$DOTFILES/sync-agent-plugins.sh" --force all || true

if command -v vim >/dev/null 2>&1; then
	curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
		https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
	vim +'PlugInstall --sync' +qa
fi

mkdir -p "$HOME/.config"
if [ -e "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
	mv "$HOME/.config/nvim" "$HOME/.config/nvim.bak"
fi
ln -nfs "$DOTFILES/nvim" "$HOME/.config/nvim"

if [ "$OS" = "Darwin" ]; then
	mkdir -p "$HOME/Library/Fonts"
	for f in "$DOTFILES"/fonts/*; do
		[ -f "$f" ] || continue
		cp "$f" "$HOME/Library/Fonts/"
	done

	# rustup은 스스로 업데이트하므로 Brewfile 대신 공식 설치 스크립트로 설치한다.
	# cargo를 PATH에 넣는 줄은 설치 스크립트가 ~/.zshenv와 ~/.profile에 추가한다.
	if [ ! -x "$HOME/.cargo/bin/rustup" ]; then
		curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
	fi
fi

# sh로 도는 이 스크립트는 .zshrc를 읽지 않으므로, mise shim 경로를 직접 PATH에 넣는다.
export PATH="${MISE_DATA_DIR:-$HOME/.local/share/mise}/shims:$PATH"
mise use --global node@24 python@3.15

# mason이 node를 쓰므로 런타임 설정 뒤에 실행한다.
# Lazy install이 lazy-lock.json을 다시 쓰므로, 커밋된 파일을 되돌린 뒤 restore로 그 버전에 맞춘다.
if command -v nvim >/dev/null 2>&1; then
	nvim_lock="$DOTFILES/nvim/lazy-lock.json"
	nvim_lock_backup="$(mktemp)"
	cp "$nvim_lock" "$nvim_lock_backup"
	nvim --headless "+Lazy! install" +qa
	cp "$nvim_lock_backup" "$nvim_lock"
	rm -f "$nvim_lock_backup"
	nvim --headless "+Lazy! restore" +qa
fi

if [ "$OS" = "Darwin" ]; then
	sh "$DOTFILES/macos.sh"
fi

echo "Done. Open a new terminal (or run: exec zsh) to load your shell."
