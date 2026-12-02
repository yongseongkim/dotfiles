export ZSH="$HOME/.oh-my-zsh"

export LANG=ko_KR.UTF-8
export LC_ALL=ko_KR.UTF-8

# asdf 0.16+ (Go rewrite): no asdf.sh anymore — add shims + completions to PATH/fpath
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
fpath=(${ASDF_DATA_DIR:-$HOME/.asdf}/completions $fpath)

autoload -Uz compinit && compinit

source $ZSH/oh-my-zsh.sh

export PATH=/opt/homebrew/bin:$PATH
export PATH="$HOME/.local/bin:$PATH"

eval "$(zoxide init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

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

# SessionStart 훅은 첫 메시지 직전에 돌아 플러그인 로드보다 늦고, plugins.json만으로는 agy가 플러그인을 읽지 못한다.
# 그래서 agy를 띄우기 전에 agent-plugins를 pull하고 심볼릭 링크를 맞춘다.
agy() {
    local p link
    if [ -d "$HOME/agent-plugins/.git" ]; then
        GIT_TERMINAL_PROMPT=0 git -C "$HOME/agent-plugins" \
            -c http.lowSpeedLimit=1 -c http.lowSpeedTime=5 \
            pull --ff-only --quiet 2>/dev/null || true
    fi
    if [ -d "$HOME/agent-plugins/plugins" ]; then
        mkdir -p "$HOME/.gemini/config/plugins"
        for p in "$HOME/agent-plugins/plugins"/*(/N); do
            [ -f "$p/plugin.json" ] && ln -sfn "$p" "$HOME/.gemini/config/plugins/${p:t}"
        done
        for link in "$HOME/.gemini/config/plugins"/*(@N); do
            case "$(readlink "$link")" in
                "$HOME/agent-plugins/plugins/"*) [ -f "$link/plugin.json" ] || rm -f "$link" ;;
            esac
        done
    fi
    command agy "$@"
}

alias disktop10="du -shx * | sort -rh | head -10"
alias cl="claude"
alias homelab-db='ssh -N -o ExitOnForwardFailure=yes -L 15432:10.43.166.166:5432 homelab'

source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# fieldtheory-cli: point at the second-brain repo (only if it's checked out)
if [ -d "$HOME/Documents/workspace.nosync/second-brain" ]; then
    export FT_DATA_DIR="$HOME/Documents/workspace.nosync/second-brain/bookmarks"
    export FT_LIBRARY_DIR="$HOME/Documents/workspace.nosync/second-brain/library"
    export FT_COMMANDS_DIR="$HOME/Documents/workspace.nosync/second-brain/commands"
fi

if [ "$TMUX" = "" ]; then tmux; fi
