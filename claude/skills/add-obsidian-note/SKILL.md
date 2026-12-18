---
name: add-obsidian-note
description: >
  Save notes and insights to Obsidian vault during work.
  Use when the user says "save this", "note this", "remember this",
  "メモしておいて", "記録して", "ノートに残して", or wants to capture learnings.
argument-hint: "[title] or [title: content]"
allowed-tools: Write, Read, Glob
---

# Obsidian Vault メモ追加

作業中に見つけた知見やメモをObsidian vaultの `Clippings/` フォルダに保存します（AIが書いた文章は Clippings に置く方針）。

## 保存先

`~/ghq/github.com/coyotekojote/obsidian-vault/Clippings/`

## 手順

1. **引数を解析**
   - `$ARGUMENTS` が `タイトル: 内容` の形式なら分割
   - それ以外なら全体をタイトルとして扱い、会話の文脈から内容を生成

2. **ファイル名を生成**
   - フォーマット: `<タイトル>.md`（題名そのまま。日時は付けない）
   - タイトルからファイル名に使えない文字（`/` `\` `:` `*` `?` `"` `<` `>` `|` `#` `^` `[` `]`）を除去
   - 同名のファイルが既にある場合は上書きせず、ユーザーに確認する
   - 例: `Reactのカスタムフック.md`

3. **今日の日付を取得**
   - `date '+%Y-%m-%d'` で今日の日付を取得

4. **メモファイルを作成**
   以下のテンプレートを使用:

   ```markdown
   ---
   created: YYYY-MM-DD
   source: claude-code
   tags:
     - claudeメモ
   ---

   # タイトル

   内容

   ## 関連
   -
   ```

5. **保存先に書き込み**
   - Write ツールを使って `~/ghq/github.com/coyotekojote/obsidian-vault/Clippings/` に保存

6. **完了を報告**
   - 保存したファイルパスを表示
   - 内容のサマリーを表示

## 注意事項

- タイトルが空の場合は、会話の文脈から適切なタイトルを生成する
- 内容が指定されていない場合は、直前の会話から関連する情報を抽出してメモを作成する
- 日本語のタイトルはそのまま使用可能
