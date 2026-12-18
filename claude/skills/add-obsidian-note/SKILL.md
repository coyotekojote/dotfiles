---
name: add-obsidian-note
description: >
  AI（Claude・muse など）が書いた文章を Obsidian vault の Clippings/ に保存する。
  回答・調査結果・要約・設計メモ・レビュー結果・コマンドの解説など、AI が生成した内容はすべて対象。
  Use when the user says "save this", "note this", "remember this",
  "メモしておいて", "記録して", "ノートに残して", "この回答を保存", "Clippingsに入れて",
  or wants to keep something the AI wrote or found.
argument-hint: "[title] or [title: content]"
allowed-tools: Write, Read, Glob
---

# AI が書いた文章を Clippings に保存

AI が書いた文章（回答・調査・要約・解説など）は、vault では他人の文章と同じ扱いで `Clippings/` に置く。自分の言葉で書いたものは対象外（ルート直下に置く）。

vault 自体の中（obsidian-vault リポジトリ）で作業しているときは、vault の `AGENTS.md` と `.claude/skills/save-ai-note` が同じ内容の正本。このスキルは、他のリポジトリで作業中に vault へ保存するための入口（絶対パス版）。

## 保存先

`~/ghq/github.com/coyotekojote/obsidian-vault/Clippings/`

## 置き場所の判断

| 内容 | 置き場所 |
|------|---------|
| AI が書いた文章（このスキルの対象） | `Clippings/`（`source` に AI の名前） |
| ユーザーが自分の言葉で書いたメモ | ルート直下 |
| 本・映画など外部の事物のノート | `References/` |

## 手順

1. **引数を解析**
   - `$ARGUMENTS` が `タイトル: 内容` の形式なら分割
   - それ以外なら全体をタイトルとして扱い、会話の文脈から内容を生成
   - 内容が指定されていなければ、直前の会話から保存したい部分を抜き出す。ユーザーの発言をそのまま写さず、AI が書いた内容だけを入れる

2. **ファイル名を生成**
   - フォーマット: `<タイトル>.md`（題名そのまま。日時は付けない）
   - 使えない文字（`/` `\` `:` `*` `?` `"` `<` `>` `|` `#` `^` `[` `]`）は全角にする（例: `:` → `：`、`?` → `？`、`#` → `＃`）
   - 同名のファイルが既にある場合は上書きせず、ユーザーに確認する
   - 例: `Reactのカスタムフック.md`

3. **今日の日付を取得**
   - `date '+%Y-%m-%d'` で取得する

4. **メモファイルを作成**

   ```markdown
   ---
   created: YYYY-MM-DD
   source: <AI の名前>
   ---

   # タイトル

   内容

   ## 関連
   - [[関連するノート]]
   ```

   - `source` は、このスキルを実行している AI の名前にする（Claude Code なら `claude-code`、muse なら `muse`。分からなければ `ai`）
   - `tags` は付けない（`claudeメモ` などの分類タグは廃止済み）。内容に関するタグ（`vim`、`Rails` など）が明らかな場合だけ付ける
   - `## 関連` は、vault 内に実在する関連ノートがあるときだけ `[[題名]]` で書く。無ければ見出しごと省略する
   - 内部リンクは wikilink（`[[ ]]`）。標準の Markdown リンクは使わない

5. **保存先に書き込み**
   - Write ツールで `~/ghq/github.com/coyotekojote/obsidian-vault/Clippings/<タイトル>.md` に保存する

6. **完了を報告**
   - 保存したファイルパスと、内容のサマリーを表示する

## 注意事項

- タイトルが空の場合は、会話の文脈から適切なタイトルを付ける
- 日本語のタイトルはそのまま使える
- vault のルール（フォルダを増やさない・UID を使わない・日付は `YYYY-MM-DD`）は vault の README が正本
