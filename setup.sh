#!/usr/bin/env bash

# マシンの役割: desktop（普段使い。GUIアプリも入れる）か server（Rex上でエージェントを動かす常時起動機）
# ~/.dotfiles-profile（private/work: 誰のための設定か）とは別の軸
if [ ! -f "$HOME/.dotfiles-role" ]; then
  read -rp "This machine's role (desktop/server): " role
  echo "$role" > "$HOME/.dotfiles-role"
fi
ROLE=$(cat "$HOME/.dotfiles-role")

# Nix (https://determinate.systems/nix-installer/)
# curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
# 上記でNixをインストール後、新しいシェルを開いてから以下を実行

# home-manager（初回のみ）
# --impure: home.nixがユーザー名/ホームを環境変数から取得するため必須
nix run home-manager/master -- switch --flake ~/ghq/github.com/coyotekojote/dotfiles/nix#coyotekojote --impure

# Homebrew（Nixにないものの補完用）
[ "$ROLE" = "desktop" ] && brew install --cask ghostty
brew install nodebrew

# ax — AI時代のcurl（https://github.com/yusukebe/ax）
# NixにもHomebrewにも無いため公式インストーラで~/.local/binに導入
curl -fsSL https://ax.yusuke.run/install | sh

# Nix installer等が書いた既存の内容を残すため、上書きせず未追記のときだけ末尾に足す
grep -q GHOSTTY_ZSH_ZDOTDIR /etc/zshenv 2>/dev/null || cat << 'ZSHENV' | sudo tee -a /etc/zshenv > /dev/null
# Ghostty shell integrationとの競合回避
# Ghosttyはzsh起動前にZDOTDIRを自身のintegrationディレクトリに一時設定し、
# GHOSTTY_ZSH_ZDOTDIRに保存された値でZDOTDIRを復元する。
# /etc/zshenvで無条件にZDOTDIRを上書きするとintegrationが読み込まれないため、
# Ghostty環境ではGHOSTTY_ZSH_ZDOTDIRに正しいパスを設定してintegration側に復元を委ねる。
if [[ -n "$GHOSTTY_RESOURCES_DIR" ]]; then
    export GHOSTTY_ZSH_ZDOTDIR="$HOME/.config/zsh"
else
    export ZDOTDIR="$HOME/.config/zsh"
fi
ZSHENV

ln -s ~/ghq/github.com/coyotekojote/dotfiles/.gitconfig ~/.gitconfig
# グローバル gitignore（.gitconfig の core.excludesfile）。リポジトリ直下の .gitignore と区別するため別名で置く
ln -sfn ~/ghq/github.com/coyotekojote/dotfiles/gitignore_global ~/.gitignore
ln -s ~/ghq/github.com/coyotekojote/dotfiles/zsh ~/.config/
[ "$ROLE" = "desktop" ] && ln -s ~/ghq/github.com/coyotekojote/dotfiles/ghostty ~/.config/
ln -s ~/ghq/github.com/coyotekojote/dotfiles/mise ~/.config/
ln -s ~/ghq/github.com/coyotekojote/dotfiles/sheldon ~/.config/
ln -s ~/ghq/github.com/coyotekojote/dotfiles/nvim ~/.config/

# hunk: 同ディレクトリにhunk自身が書くstate.jsonがあるため、ディレクトリごとではなくconfig.tomlのみリンク
mkdir -p ~/.config/hunk
ln -sfn ~/ghq/github.com/coyotekojote/dotfiles/hunk/config.toml ~/.config/hunk/config.toml

# rex: Rex自身が同ディレクトリに書くファイルを取り込まないよう、init.luaのみリンク
mkdir -p ~/.config/rex
ln -sfn ~/ghq/github.com/coyotekojote/dotfiles/rex/init.lua ~/.config/rex/init.lua

# rex CLI: Rex内のターミナルではREX_BIN_DIRがPATHに入るが、ssh等の外からも使えるよう~/.local/binにリンク
# Versions/Current を指すので、Rexが更新されてもリンクは張り直さなくてよい
REX_APP_BIN="$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
if [ -x "$REX_APP_BIN" ]; then
  mkdir -p ~/.local/bin
  ln -sfn "$REX_APP_BIN" ~/.local/bin/rex
fi

# Create symlinks for Claude Code
mkdir -p ~/.claude
ln -s ~/ghq/github.com/coyotekojote/dotfiles/claude/CLAUDE.md ~/.claude/CLAUDE.md
ln -s ~/ghq/github.com/coyotekojote/dotfiles/claude/commands ~/.claude/commands

# Claude settings: マシンごとに別ファイルを使う
# - private: claude/settings.private.json（このリポジトリ）
# - work:    dotfiles-private側のclaude/settings.work.json（仕事用の情報を含むため非公開リポジトリで管理）
# プロファイルは ~/.dotfiles-profile に "private" か "work" を書いて指定
if [ ! -f "$HOME/.dotfiles-profile" ]; then
  read -rp "This machine's profile (private/work): " profile
  echo "$profile" > "$HOME/.dotfiles-profile"
fi
PROFILE=$(cat "$HOME/.dotfiles-profile")
PRIVATE_REPO=~/ghq/github.com/coyotekojote/dotfiles-private
if [ "$PROFILE" = "work" ]; then
  CLAUDE_SETTINGS="$PRIVATE_REPO/claude/settings.work.json"
  if [ ! -f "$CLAUDE_SETTINGS" ]; then
    mkdir -p "$PRIVATE_REPO/claude"
    cp ~/ghq/github.com/coyotekojote/dotfiles/claude/settings.private.json "$CLAUDE_SETTINGS"
    echo "Created $CLAUDE_SETTINGS from private template (edit for work use)"
  fi
else
  CLAUDE_SETTINGS=~/ghq/github.com/coyotekojote/dotfiles/claude/settings.private.json
fi
ln -sf "$CLAUDE_SETTINGS" ~/.claude/settings.json

# Claude Code skills: 公開・非公開リポジトリ両方からスキルごとに個別リンク
mkdir -p ~/.claude/skills
for skill in ~/ghq/github.com/coyotekojote/dotfiles/claude/skills/*/; do
  ln -sfn "$skill" ~/.claude/skills/"$(basename "$skill")"
done

# Private dotfiles overlay (https://github.com/coyotekojote/dotfiles-private)
if [ -d "$PRIVATE_REPO/claude/skills" ]; then
  for skill in "$PRIVATE_REPO"/claude/skills/*/; do
    [ -d "$skill" ] && ln -sfn "$skill" ~/.claude/skills/"$(basename "$skill")"
  done
fi
# work プロファイル専用スキル
if [ "$PROFILE" = "work" ] && [ -d "$PRIVATE_REPO/claude/skills-work" ]; then
  for skill in "$PRIVATE_REPO"/claude/skills-work/*/; do
    [ -d "$skill" ] && ln -sfn "$skill" ~/.claude/skills/"$(basename "$skill")"
  done
fi

# Rex公式スキル: 中身は「rex __internal skill を実行せよ」というスタブで、Rex本体の更新に追従するため
# リポジトリでは持たず rex skill setup に置かせる。SessionStart フックは settings.*.json で管理済みなので、
# ここでは追加済みと判定されて設定ファイルは書き換わらない
if command -v rex >/dev/null 2>&1 || [ -x ~/.local/bin/rex ]; then
  PATH="$HOME/.local/bin:$PATH" rex skill setup --agent claude
fi

# herdr: work用のヘルパースクリプト(private側で管理)をリンク
# ~/.config/herdr にはherdr自身が書くsocket/log/state類があるため、ディレクトリごとではなくファイル単位
if [ "$PROFILE" = "work" ] && [ -d "$PRIVATE_REPO/herdr" ]; then
  mkdir -p ~/.config/herdr
  for helper in "$PRIVATE_REPO"/herdr/*; do
    [ -f "$helper" ] && ln -sfn "$helper" ~/.config/herdr/"$(basename "$helper")"
  done
fi

# Create ~/.claude/settings.local.json if not exists (machine-local, not git-managed)
if [ ! -f "$HOME/.claude/settings.local.json" ]; then
  cat > "$HOME/.claude/settings.local.json" <<'EOF'
{
  "model": "sonnet"
}
EOF
  echo "Created ~/.claude/settings.local.json (machine-local settings)"
fi

# Raycast Script Commands
if [ "$ROLE" = "desktop" ]; then
  mkdir -p ~/.config/raycast
  ln -s ~/ghq/github.com/coyotekojote/dotfiles/raycast/script ~/.config/raycast/script
fi

# server: 電源接続中はスリープさせない（ディスプレイのスリープは許可）。エージェントの長時間作業を止めないため
if [ "$ROLE" = "server" ]; then
  sudo pmset -c sleep 0 disksleep 0
fi
