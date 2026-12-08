eval "$(sheldon source)"

# zsh completion system の初期化（.zshrc.localよりも先に読み込む）
autoload -Uz compinit
compinit

# history
HISTFILE=~/ghq/github.com/coyotekojote/dotfiles/zsh/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_dups
setopt share_history

# alias

alias ll='ls -la'

# git
alias gch='git checkout'
alias gd='git diff'
alias gdno='git diff --name-only'
alias gcm='git commit'
alias gl='git log'
alias glp='git log -p'
alias gpo='git push origin HEAD'

# neovim
alias nv='nvim'

# claude
alias cl='claude'

# Rex: リポジトリ名の Rex セッションに新しいタブを開き、worktree 上で Claude Code を起動する
# 例: rwt papyrus fix-auth "認証のバグを直して"
rwt() {
  [ $# -ge 2 ] || { echo "usage: rwt REPO WORKTREE [PROMPT]" >&2; return 2; }
  ~/ghq/github.com/coyotekojote/dotfiles/claude/skills/opening-claude-in-rex-tab/scripts/open-claude-tab.sh -s -w "$2" "$1" "${@:3}"
}

# gitのブランチ情報を表示する
autoload -Uz vcs_info
precmd_vcs_info() { vcs_info }
precmd_functions+=( precmd_vcs_info )
setopt prompt_subst
zstyle ':vcs_info:git:*' formats '(%b)'
PROMPT='%B%~ ${vcs_info_msg_0_} %# %b'
zle_highlight+=(default:bold)

# path
export PATH="$HOME/.nodebrew/current/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# peco
# ghq + peco でリポジトリに移動する関数
function peco-src() {
  # ghqで管理するリポジトリのパスを取得 (-p オプション) し、pecoに渡す
  # --query "$LBUFFER" で、現在のコマンドラインバッファの内容を初期クエリとする
  local selected_dir=$(ghq list -p | peco --query "$LBUFFER")

  # pecoで何かが選択された場合
  if [ -n "$selected_dir" ]; then
    # コマンドラインバッファ (BUFFER) に cd コマンドを設定
    # パスにスペースが含まれる場合を考慮し、適切に引用符を追加
    BUFFER="cd \"${selected_dir}\""
    # バッファの内容を実行する
    zle accept-line
  # else # オプション: キャンセル時の処理
    # zle send-break # Ctrl-C をシミュレートしてキャンセルを示す
  fi
  # 実行後またはキャンセル後、画面をクリアする
  zle clear-screen
}

# 定義した関数を Zsh Line Editor (zle) のウィジェットとして登録
zle -N peco-src

# キーバインドを設定 (ctrl-])
bindkey '^]' peco-src



# search a destination from cdr list
function peco-get-destination-from-cdr() {
  cdr -l | \
  sed -e 's/^[[:digit:]]*[[:blank:]]*//' | \
  peco --query "$LBUFFER"
}

# 過去に実行したコマンドを選択。(ctrl-r)
function peco-select-history() {
  BUFFER=$(\history -n -r 1 | peco --query "$LBUFFER")
  CURSOR=$#BUFFER
  zle clear-screen
}
zle -N peco-select-history
bindkey '^r' peco-select-history

# 端末固有の設定ファイルがあれば読み込む
if [[ -f ~/ghq/github.com/coyotekojote/dotfiles/zsh/.zshrc.local ]]; then
  source ~/ghq/github.com/coyotekojote/dotfiles/zsh/.zshrc.local
fi

# Created by `pipx` on 2025-05-01 02:03:48
export PATH="$PATH:/Users/y-otake/.local/bin"

eval "$(mise activate zsh)"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
# safe-chain (インストーラが絶対パスで追記するため$HOMEに置き換え。未導入マシンでも起動が壊れないよう存在チェック)
[ -f "$HOME/.safe-chain/scripts/init-posix.sh" ] && source "$HOME/.safe-chain/scripts/init-posix.sh"
