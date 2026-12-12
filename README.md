# dotfiles

## 管理対象

### パッケージ管理

- [Nix](https://nixos.org/) + [home-manager](https://github.com/nix-community/home-manager) — パッケージ管理のメイン
  - 設定は `nix/home.nix` で管理
    - ユーザー名/ホームディレクトリは環境変数（`USER`/`HOME`）から取得するため、複数マシンで同じ設定を使い回せる
  - パッケージ追加後は `home-manager switch --flake ~/ghq/github.com/coyotekojote/dotfiles/nix#coyotekojote --impure` を実行
    - `--impure` は `home.nix` が環境変数を参照するため必須
  - `nix flake update` でパッケージ更新
  - GUI・メディア系のパッケージは役割（`~/.dotfiles-role`）が `desktop` のときだけ入る。`server` は最小構成
- [Homebrew](https://brew.sh/ja/) — Nixにないもの（GUIアプリ等）の補完用
- [mise](https://mise.jdx.dev/) — Ruby等ランタイムのバージョン管理

### terminal

- [ghostty](https://ghostty.org/)


### shell

- zsh
- プラグイン管理には[sheldon](https://github.com/rossmacarthur/sheldon)を使用
  - [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) — 入力中に履歴ベースの候補をグレー表示
  - [zsh-completions](https://github.com/zsh-users/zsh-completions) — 追加のTab補完定義
- 端末固有の設定等、git管理したくない項目がある場合には `/zsh/.zshrc.local` を作成してその中に記載する
- `Control + ]` でghq配下のリポジトリ、`Control + R` でコマンド履歴をpecoで検索できる（`zsh/peco.zsh`。peco/ghq未導入なら何もしない）

### git

- グローバルの`.gitconfig`を管理
- ghqはSSHをデフォルトで使用（`url.insteadOf`設定）
- 全リポジトリ共通の gitignore は `gitignore_global`（`~/.gitignore` にリンクし、`core.excludesfile` で読む）
  - `claude --worktree` が作る `.claude/worktrees/` を無視する
- 端末固有の設定等、git管理したくない項目がある場合には `~/.gitconfig-local` を作成してその中に記載する
  - 例: 特定ディレクトリでは別のgitconfigを読み込みたい場合
    ```gitconfig
    [includeIf "gitdir:~/ghq/github.com/your-org/"]
      path = ~/.gitconfig-work
    ```

### Claude Code

- 設定はマシンプロファイル（`~/.dotfiles-profile` の `private` / `work`）で切り替え
  - private: このリポジトリの `claude/settings.private.json`
  - work: [dotfiles-private](https://github.com/coyotekojote/dotfiles-private)（非公開）の `claude/settings.work.json`
- 非公開のスキル等は dotfiles-private を隣にcloneしておくと `setup.sh` が重ねてリンクする

### Rex

- 設定は `rex/init.lua`（`~/.config/rex/init.lua` にリンク）
- `setup.sh` が `rex` コマンドを `~/.local/bin` にリンクし、`rex skill setup` で Rex 公式スキルを入れる
  - Rex がセッション開始時に文脈を渡す SessionStart フックは `claude/settings.*.json` で管理
- 並行作業は「リポジトリ = Rex セッション、タスク = タブ（git worktree + Claude Code）」で分ける
  - `rwt REPO WORKTREE [PROMPT]` でリポジトリ名のセッションにタブを開いて Claude を起動
  - Claude からは `opening-claude-in-rex-tab` スキルで同じことができる

## 使い方

### 初期設定時

1. [Nix](https://determinate.systems/nix-installer/) をインストール
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
   ```
2. [Homebrew](https://brew.sh/ja/) をインストール
3. このリポジトリをローカルにclone（ghqを使用する想定）
   - 非公開設定を使う場合は [dotfiles-private](https://github.com/coyotekojote/dotfiles-private) も同じ階層にclone
4. `bash setup.sh` を実行
   - 初回にマシンのプロファイル（`private` / `work`）と役割（`desktop` / `server`）を聞かれる
     - プロファイル（`~/.dotfiles-profile`）: 誰のための設定か。Claude の settings と非公開スキルを切り替える
     - 役割（`~/.dotfiles-role`）: `desktop` は普段使いの Mac で、GUI アプリ（ghostty、Raycast）も入れる。`server` は Rex 上でエージェントを動かす常時起動機で、GUI アプリを入れず、電源接続中はスリープしない
