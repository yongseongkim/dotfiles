export ZSH="$HOME/.oh-my-zsh"

# WSL처럼 ko_KR.UTF-8 로케일이 없는 환경에서 강제로 지정하면 매 명령마다 로케일 경고가 뜬다.
if [[ "$OSTYPE" == darwin* ]] || locale -a 2>/dev/null | grep -qi '^ko_KR\.utf-\?8$'; then
    export LANG=ko_KR.UTF-8
    export LC_ALL=ko_KR.UTF-8
fi

autoload -Uz compinit && compinit

source $ZSH/oh-my-zsh.sh

if [ -d /opt/homebrew/bin ]; then
    export PATH="/opt/homebrew/bin:$PATH"
elif [ -d /home/linuxbrew/.linuxbrew/bin ]; then
    export PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"
fi
export PATH="$HOME/.local/bin:$PATH"

command -v mise >/dev/null && eval "$(mise activate zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# Linux/WSL에는 macOS 키체인이 없으므로 파일 백엔드를 쓴다.
if [[ "$OSTYPE" == linux* ]]; then
    export AWS_VAULT_BACKEND=file
fi
[ -d "$HOME/go" ] && export GOPATH="$HOME/go"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Android SDK (only if installed)
if [ -d "$HOME/Library/Android/sdk" ]; then
    export ANDROID_HOME="$HOME/Library/Android/sdk"
    export PATH="$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/tools/bin:$ANDROID_HOME/platform-tools"
    alias adbshot="adb shell screencap -p | perl -pe 's/\x0D\x0D\x0A/\x0A/g' > screen.png"
fi

# Java: Corretto 17 (only if installed)
if [ -d "$HOME/Library/Java/JavaVirtualMachines/corretto-17.0.10/Contents/Home" ]; then
    export JAVA_HOME="$HOME/Library/Java/JavaVirtualMachines/corretto-17.0.10/Contents/Home"
    export PATH="$JAVA_HOME/bin:$PATH"
fi

lg()
{
    export LAZYGIT_NEW_DIR_FILE=~/.lazygit/newdir

    lazygit "$@"

    if [ -f $LAZYGIT_NEW_DIR_FILE ]; then
            cd "$(cat $LAZYGIT_NEW_DIR_FILE)"
            rm -f $LAZYGIT_NEW_DIR_FILE > /dev/null
    fi
}

# 실행 전에 ~/agent-plugins의 변경을 확인해 각 도구의 플러그인을 맞춘다.
# HEAD가 그대로면 즉시 건너뛰므로 평소 실행 지연이 거의 없다.
agy() {
    sh "$HOME/dotfiles/sync-agent-plugins.sh" agy || true
    command agy "$@"
}

claude() {
    case "${1:-}" in
        plugin|plugins) ;;
        *) sh "$HOME/dotfiles/sync-agent-plugins.sh" claude || true ;;
    esac
    command claude "$@"
}

codex() {
    case "${1:-}" in
        plugin|plugins) ;;
        *) sh "$HOME/dotfiles/sync-agent-plugins.sh" codex || true ;;
    esac
    command codex "$@"
}

alias sync-agent-plugins='sh "$HOME/dotfiles/sync-agent-plugins.sh" --force all'

alias disktop10="du -shx * | sort -rh | head -10"
alias cl="claude"
alias homelab-db='ssh -N -o ExitOnForwardFailure=yes -L 15432:10.43.166.166:5432 homelab'

if [ -f /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme ]; then
    source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
elif [ -f "${ZSH_CUSTOM:-$ZSH/custom}/themes/powerlevel10k/powerlevel10k.zsh-theme" ]; then
    source "${ZSH_CUSTOM:-$ZSH/custom}/themes/powerlevel10k/powerlevel10k.zsh-theme"
elif [ -f /home/linuxbrew/.linuxbrew/share/powerlevel10k/powerlevel10k.zsh-theme ]; then
    source /home/linuxbrew/.linuxbrew/share/powerlevel10k/powerlevel10k.zsh-theme
fi
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# fieldtheory-cli: point at the second-brain repo (only if it's checked out)
if [ -d "$HOME/Documents/workspace.nosync/second-brain" ]; then
    export FT_DATA_DIR="$HOME/Documents/workspace.nosync/second-brain/bookmarks"
    export FT_LIBRARY_DIR="$HOME/Documents/workspace.nosync/second-brain/library"
    export FT_COMMANDS_DIR="$HOME/Documents/workspace.nosync/second-brain/commands"
fi

if [ "$TMUX" = "" ] && command -v tmux >/dev/null; then tmux; fi
