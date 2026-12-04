---
name: attaching-pr-screenshots
description: UI・画面の変更を含むPRに、実際の画面スクリーンショットを撮って添付する。アプリを起動→Chrome自動操作で変更後の状態を再現→スクショをファイル保存→gh の --attach でPR本文に画像を添付、まで行う。「PRにスクショを貼って」「画面の変更をPRで見せたい」、または画面に見える変更を含むPRを作成する時に使用。
---

# PRへの画面スクリーンショット添付

画面に見える変更を含むPRでは、変更後のスクリーンショットを撮ってPR本文に添付する。
リポジトリに画像はコミットしない（gh の --attach で user-attachments にホストさせる）。

## ワークフロー

### 1. アプリを起動する

プロジェクトの起動方法（`npm run dev` 等）でアプリをバックグラウンド起動し、URLを控える。
起動方法はプロジェクトのスキル・README・package.json から判断する。

### 2. 変更後の状態を再現してスクショを撮る

claude-in-chrome でアプリを開き、**変更が伝わる状態**まで操作する
（新機能ならそれを有効にした状態。デフォルト表示と変わらない画面は撮らない）。

状態ができたら、`computer` の screenshot アクションに `save_to_disk: true` を付けて
ビューポートをファイル保存する（返ってくるパスを控える）。

- ページ下部の余白が大きければ ffmpeg でクロップする:
  `ffmpeg -y -i in.jpg -vf "crop=W:H:0:0" out.png`（sips の crop は中央基準なので不向き）
- 撮った画像は Read で開いて、意図した状態が写っているか必ず確認する
- 複数の状態（before/after、モード別）が有効なら複数枚撮る
- 操作の流れ自体が本題なら `gif_creator` で録画GIFにしてもよい（GIFもPRに添付可能）
- ホイールズーム等を dispatch する必要があれば `javascript_tool` で
  `el.dispatchEvent(new WheelEvent('wheel', {deltaY: -100, clientX, clientY, bubbles: true, cancelable: true}))`
  （`computer` の scroll はアプリ独自の wheel ハンドラに届かないことがある）

#### スマホ・タブレット向け（レスポンシブ）の変更

claude-in-chrome ではデバイス幅やタッチを再現できないので、Playwright で幅ごとに撮る。

- `playwright-core` が入っていれば、`chromium.launch({ executablePath: "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" })` でシステムの Chrome を使う（ブラウザの追加ダウンロード不要）
- `browser.newPage({ viewport: { width, height }, deviceScaleFactor: 2, isMobile: true, hasTouch: true })` で開く。iPhone なら 375×667・430×932、iPad なら縦 820×1180・横 1180×820
- 操作は `locator.click()` で実際にタップする。`dispatchEvent('click')` は他の要素に覆われていても押せてしまい、「覆われてタップできない」不具合を見逃す
- `document.documentElement.scrollWidth` が画面幅と同じかを確かめ、横へのはみ出しを検出する
- スクリプトはリポジトリ直下に一時的に置かないと `playwright-core` を解決できない。撮影後に消す

### 3. PRに添付する

`gh` 2.99.0 以降の `--attach` で、画像をアップロードして本文に差し込む（`gh --version` で確認）。

1. 画像のあるディレクトリに移り、`gh pr view <n> --json body -q .body > body.md` で本文を取る
2. `body.md` の末尾（attribution 行の前）に「## スクリーンショット」見出し＋1行説明＋
   `![説明](./shot.png)` を足す。パスは `--attach` に渡すものと同じ相対パスにする
3. `gh pr edit <n> --body-file body.md --attach ./shot.png`（複数なら `--attach` を繰り返す）。
   本文のローカルパスは `https://github.com/user-attachments/assets/...` に置き換わる
4. `gh pr view <n> --json body` で URL に置き換わったことを確かめる
5. 非公開リポジトリの添付画像は curl では HTML が返り、表示を確かめられない。
   ブラウザで PR を開けるなら開いて確認し、開けないならユーザーに確認を頼む

コメントに貼るなら `gh pr comment <n> --body-file body.md --attach ./shot.png`。

## うまくいかない時

- **claude-in-chrome が使えない**: Playwright にフォールバックする。
  `npx playwright screenshot --viewport-size=1440,900 <url> out.png`（要 `npx playwright install chromium`）。
  操作が必要な状態は小さなスクリプトで再現する
- **`gh` が 2.99.0 より古く `--attach` が無い**: dotfiles の nix で gh を上げる（managing-dotfiles スキル）
- **どうしても本文に入れられない**: PRへの通常コメントとして投稿する（本文編集にこだわらない）
