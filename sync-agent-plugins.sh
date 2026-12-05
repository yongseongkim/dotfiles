#!/bin/sh

set -eu

REPO="$HOME/agent-plugins"
GITHUB_REPO="yongseongkim/agent-plugins"
MARKETPLACE="yongseong-plugins"
CACHE_DIR="$HOME/.cache/agent-plugins-sync"

# bootstrap.sh는 .zshrc를 읽지 않으므로 claude, agy, codex가 설치된 경로를 PATH에 직접 넣는다.
export PATH="$HOME/.local/bin:$PATH"

FORCE=0
if [ "${1:-}" = "--force" ]; then
	FORCE=1
	shift
fi

TARGET="${1:-all}"

ensure_repo() {
	if [ ! -d "$REPO/.git" ]; then
		GIT_TERMINAL_PROMPT=0 git \
			-c http.lowSpeedLimit=1 -c http.lowSpeedTime=5 \
			clone --quiet "https://github.com/$GITHUB_REPO.git" "$REPO" >/dev/null 2>&1 || return 1
	else
		GIT_TERMINAL_PROMPT=0 git -C "$REPO" \
			-c http.lowSpeedLimit=1 -c http.lowSpeedTime=5 \
			pull --ff-only --quiet >/dev/null 2>&1 || true
	fi
}

cached_head() {
	[ -f "$CACHE_DIR/$1.head" ] && cat "$CACHE_DIR/$1.head" || true
}

write_cached_head() {
	tool="$1"
	head="$2"
	mkdir -p "$CACHE_DIR"
	tmp="$(mktemp "$CACHE_DIR/$tool.head.XXXXXX")"
	printf '%s\n' "$head" >"$tmp"
	mv "$tmp" "$CACHE_DIR/$tool.head"
}

agy_links_complete() {
	for p in "$REPO/plugins"/*; do
		[ -f "$p/plugin.json" ] || continue
		[ -L "$HOME/.gemini/config/plugins/$(basename "$p")" ] || return 1
	done
	return 0
}

sync_agy() {
	head="$1"
	if [ "$FORCE" -eq 0 ] && [ "$(cached_head agy)" = "$head" ] && agy_links_complete; then
		return 0
	fi

	# SessionStart 훅은 첫 메시지 직전에 돌아 플러그인 로드보다 늦고, plugins.json만으로는 agy가 플러그인을 읽지 못한다.
	mkdir -p "$HOME/.gemini/config/plugins"
	for p in "$REPO/plugins"/*; do
		[ -f "$p/plugin.json" ] || continue
		target="$HOME/.gemini/config/plugins/$(basename "$p")"
		if [ -e "$target" ] && [ ! -L "$target" ]; then
			mv "$target" "$target.bak"
		fi
		ln -nfs "$p" "$target"
	done

	for link in "$HOME/.gemini/config/plugins"/*; do
		[ -L "$link" ] || continue
		case "$(readlink "$link")" in
			"$REPO/plugins/"*) [ -f "$link/plugin.json" ] || rm -f "$link" ;;
		esac
	done

	write_cached_head agy "$head"
}

sync_claude() {
	head="$1"
	command -v claude >/dev/null 2>&1 || return 0
	if [ "$FORCE" -eq 0 ] && [ "$(cached_head claude)" = "$head" ]; then
		return 0
	fi

	claude plugin marketplace update "$MARKETPLACE" >/dev/null 2>&1 \
		|| claude plugin marketplace add "$GITHUB_REPO" >/dev/null 2>&1 \
		|| { echo "Warning: failed to sync Claude Code marketplace $MARKETPLACE" >&2; return 1; }

	ok=1
	for p in "$REPO/plugins"/*; do
		[ -f "$p/plugin.json" ] || continue
		name="$(basename "$p")"
		claude plugin install "${name}@${MARKETPLACE}" >/dev/null 2>&1 || ok=0
		claude plugin update "${name}@${MARKETPLACE}" >/dev/null 2>&1 || ok=0
	done

	if [ "$ok" -eq 1 ]; then
		write_cached_head claude "$head"
	else
		echo "Warning: failed to sync one or more Claude Code plugins" >&2
		return 1
	fi
}

sync_codex() {
	head="$1"
	command -v codex >/dev/null 2>&1 || return 0
	if [ "$FORCE" -eq 0 ] && [ "$(cached_head codex)" = "$head" ]; then
		return 0
	fi

	codex plugin marketplace add "$GITHUB_REPO" >/dev/null 2>&1 \
		|| { echo "Warning: failed to add Codex marketplace $MARKETPLACE" >&2; return 1; }
	codex plugin marketplace upgrade "$MARKETPLACE" >/dev/null 2>&1 \
		|| { echo "Warning: failed to upgrade Codex marketplace $MARKETPLACE" >&2; return 1; }

	ok=1
	for p in "$REPO/plugins"/*; do
		[ -f "$p/plugin.json" ] || continue
		name="$(basename "$p")"
		codex plugin add "${name}@${MARKETPLACE}" >/dev/null 2>&1 || ok=0
	done

	if [ "$ok" -eq 1 ]; then
		write_cached_head codex "$head"
	else
		echo "Warning: failed to sync one or more Codex plugins" >&2
		return 1
	fi
}

ensure_repo || exit 0
HEAD_REV="$(git -C "$REPO" rev-parse HEAD 2>/dev/null || true)"
[ -n "$HEAD_REV" ] || exit 0

status=0
case "$TARGET" in
	agy)
		sync_agy "$HEAD_REV" || status=1
		;;
	claude)
		sync_claude "$HEAD_REV" || status=1
		;;
	codex)
		sync_codex "$HEAD_REV" || status=1
		;;
	all)
		sync_agy "$HEAD_REV" || status=1
		sync_claude "$HEAD_REV" || status=1
		sync_codex "$HEAD_REV" || status=1
		;;
	*)
		echo "Usage: sync-agent-plugins.sh [--force] [all|agy|claude|codex]" >&2
		exit 2
		;;
esac

exit "$status"
