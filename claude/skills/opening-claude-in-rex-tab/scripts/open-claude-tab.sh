#!/usr/bin/env bash
# Rex の新しいタブ（window）で、指定リポジトリの git worktree 上に Claude Code を起動する。
# 使い方: open-claude-tab.sh [-w WORKTREE名] REPO [PROMPT]
#   REPO: 絶対パス、または ghq のリポジトリ名（例: pAIfu_viewer, coyotekojote/dotfiles）
#   PROMPT: 省略時は指示なしで起動
set -euo pipefail

worktree=""
while getopts "w:" opt; do
  case "$opt" in
    w) worktree="$OPTARG" ;;
    *) echo "usage: $0 [-w WORKTREE] REPO [PROMPT]" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[ $# -ge 1 ] || { echo "usage: $0 [-w WORKTREE] REPO [PROMPT]" >&2; exit 2; }
repo="$1"; prompt="${2:-}"

if [ -d "$repo" ]; then
  dir="$(cd "$repo" && pwd)"
else
  matches="$(ghq list --full-path | grep -iE "/${repo}\$" || true)"
  count="$(printf '%s' "$matches" | grep -c . || true)"
  if [ "$count" -eq 0 ]; then echo "リポジトリが見つからない: $repo" >&2; exit 1; fi
  if [ "$count" -gt 1 ]; then printf 'リポジトリ名が曖昧:\n%s\n' "$matches" >&2; exit 1; fi
  dir="$matches"
fi
git -C "$dir" rev-parse --git-dir >/dev/null 2>&1 || { echo "git リポジトリではない: $dir" >&2; exit 1; }

# --worktree の名前は省略可能な引数なので、省略するとプロンプトが名前として食われる。常に名前を付ける
[ -n "$worktree" ] || worktree="tab-$(date +%m%d-%H%M%S)"
label="$(basename "$dir"):$worktree"
cmd=(claude --worktree "$worktree" --name "$label")
[ -n "$prompt" ] && cmd+=("$prompt")

rex window new "$label" -c "$dir" --focus=false --interactive --keep-open --json -- "${cmd[@]}"
