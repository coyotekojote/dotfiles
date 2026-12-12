# peco によるリポジトリ移動・履歴検索
# peco / ghq が未導入のマシンでは何もしない
command -v peco >/dev/null 2>&1 || return 0

# ghq + peco でリポジトリに移動する (ctrl-])
if command -v ghq >/dev/null 2>&1; then
  function peco-src() {
    # --query "$LBUFFER" で、現在のコマンドラインバッファの内容を初期クエリとする
    local selected_dir=$(ghq list -p | peco --query "$LBUFFER")
    if [ -n "$selected_dir" ]; then
      # パスにスペースが含まれる場合を考慮して引用符を付ける
      BUFFER="cd \"${selected_dir}\""
      zle accept-line
    fi
    zle clear-screen
  }
  zle -N peco-src
  bindkey '^]' peco-src
fi

# 過去に実行したコマンドを選択 (ctrl-r)
function peco-select-history() {
  BUFFER=$(\history -n -r 1 | peco --query "$LBUFFER")
  CURSOR=$#BUFFER
  zle clear-screen
}
zle -N peco-select-history
bindkey '^r' peco-select-history
