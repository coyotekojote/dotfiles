---
name: opening-claude-in-rex-tab
description: Rex の新しいタブ（window）を開き、指定したリポジトリの git worktree 上で Claude Code を起動する。最初の指示（プロンプト）も任意で渡せる。起点のタブから作業を別タブの Claude に任せるときに使う。「別タブで Claude を起動して」「〇〇リポジトリで作業させて」「並行で進めて」「新しいウィンドウで claude」と言われたときに使用。
---

# Rex の新しいタブで Claude Code を起動する

Rex 上で動いているとき（`REX_BLOCK` が設定されているとき）だけ使える。

## 起動する

```bash
~/.claude/skills/opening-claude-in-rex-tab/scripts/open-claude-tab.sh [-s] [-w WORKTREE名] REPO [PROMPT]
```

- `REPO`: 絶対パス、または ghq のリポジトリ名（`pAIfu_viewer`、`coyotekojote/dotfiles` など。末尾が一致すれば通る）
- `-s`: 今のセッションではなく、リポジトリ名の Rex セッションにタブを開く（無ければ作り、最初のタブ `main` は本体の作業ツリーのシェルにする）。別リポジトリの作業を頼まれたときは付ける。今のリポジトリの作業なら付けない
- `-w`: worktree 名。作業内容がわかる短い英小文字のケバブケースにする（例: `issue-80`、`fix-sync`）。省略すると `tab-<日時>`
- `PROMPT`: 起動した Claude への最初の指示。省略すると指示なしで起動する

スクリプトは次のように動く。

- 必ず `claude --worktree` で worktree を分けて起動する。本体の作業ツリーと衝突させないため
- `--focus=false` で開くので、表示は起点のタブのまま変わらない
- タブ名と Claude のセッション名は `<リポジトリ名>:<worktree名>` にする
- Claude が終了してもタブは閉じない（`--keep-open`）。起動に失敗したときのエラーを読むため
- 出力の JSON に入っている `window_id` と `block_ids[0]` を、あとで状況を確認するときに使う

例:

```bash
~/.claude/skills/opening-claude-in-rex-tab/scripts/open-claude-tab.sh -w issue-80 pAIfu_viewer "Issue #80 を実装して PR を作って"
```

## 起動後

- 開いたタブの画面を読む: `rex capture -b <block_id>`
- 許可の確認が出て止まっているときは、そのタブで承認するようユーザーに伝える。勝手に `rex send` で承認しない
- 作業が終わった worktree は自動では消えない。片付けるときはユーザーに確認してから行う

## うまくいかないとき

- タブに `Workspace trust not yet accepted` と出ている: そのリポジトリで Claude を一度も開いていない。ユーザーにそのディレクトリで `claude` を一度起動し、信頼ダイアログを承認してもらってから再実行する
- 「リポジトリ名が曖昧」: 候補が表示されるので、`owner/repo` か絶対パスで指定し直す
- `rex` に繋がらない: `rex whoami --json` で、Rex 上で動いているかを確認する
