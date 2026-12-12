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

# peco / ghq（リポジトリ移動 ctrl-]、履歴検索 ctrl-r）
source ~/ghq/github.com/coyotekojote/dotfiles/zsh/peco.zsh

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
