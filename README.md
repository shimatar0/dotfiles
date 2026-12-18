# dotfiles

macOS と Ubuntu 向けの zsh、tmux、Neovim、Emacs の設定です。普段使うユーザーで実行します。リポジトリの置き場所は自由です。設定はこのディレクトリを参照するため、セットアップ後も残してください。

## 新しい環境でのセットアップ

### Ubuntu 24.04 LTS（x86_64 / ARM64）

`sudo` が使えるユーザーで以下を実行します。SSH や GUI のないサーバーでも利用できます。

```bash
sudo apt-get update
sudo apt-get install -y git ca-certificates
git clone https://github.com/shimatar0/dotfiles.git "$HOME/dev/src/dotfiles"
cd "$HOME/dev/src/dotfiles"
bash install.sh
bash install.sh --check
exec zsh
```

- `sudo` は apt の実行時だけ使います。`sudo bash install.sh` は実行しないでください。
- zsh、tmux、zoxide、ripgrep、Emacs（端末版）などは apt で導入します。既存の Emacs は 29 以上を使ってください。
- [Ubuntu 用スクリプト](scripts/ubuntu.sh) は Neovim、fzf、Sheldon、Starship、Atuin の公式リリースを SHA-256 で照合し、`~/.local/bin` に配置します。Neovim のランタイムは `~/.local/opt` に入ります。既存の対応版はそのまま使います。
- ログインシェルは変更しません。常に zsh を使う場合は `chsh -s "$(command -v zsh)"` を実行し、ログインし直します。

### macOS

[Homebrew](https://brew.sh/ja/) と Git が使える状態で実行します。

```bash
git clone https://github.com/shimatar0/dotfiles.git "$HOME/dev/src/dotfiles"
cd "$HOME/dev/src/dotfiles"
bash install.sh
bash install.sh --check
exec zsh
```

不足している CLI と [Mac 版 Emacs](https://formulae.brew.sh/cask/emacs-app) を Homebrew で導入します。既に別の Emacs がある場合は `command -v emacs` と `emacs --version` を確認してください。

### 再実行・既存環境への導入

| コマンド | 用途 |
| --- | --- |
| `bash install.sh --check` | 設定リンク、必須コマンドと一部のバージョンを変更せず確認 |
| `bash install.sh` | 不足するツール、Emacs パッケージ、Duskfox テーマとリンクを追加 |
| `bash install.sh --links-only` | パッケージ導入や通信をせず、設定リンクだけ作成 |
| `bash install.sh --check --with-vscode` | VS Code の既存設定との競合も確認 |
| `bash install.sh --links-only --with-vscode` | VS Code を含むリンクを作成 |
| `bash emacs/install.sh` | Emacs と ripgrep、Emacs の設定・パッケージだけ導入 |
| `bash tests/links.sh` | 一時ホームで再実行や競合保護をテスト |

`--check` は必須項目に不足や競合がある場合に終了コード 1 を返します。初回の `Missing` は未配置を示します。`Optional` は任意項目です。

既存の実ファイルや別のリンクがあると `Conflict` と表示して、インストール前に停止します。たとえば `~/.zshrc` がある場合は `diff -u ~/.zshrc zsh/.zshrc` で比較し、必要な設定を手元に退避してから再実行してください。差分には認証情報が含まれることがあるため、共有前に確認してください。正しいリンクは再実行しても変更しません。

Ubuntu 以外の Linux では、依存ツールを別途準備して `--links-only` を使えます。パッケージの自動導入対象は macOS と Ubuntu です。

## 配置先

| 設定元 | 標準のリンク先 |
| --- | --- |
| [zsh](zsh/.zshrc) | `~/.zshrc` |
| [Sheldon](sheldon/plugins.toml) | `~/.config/sheldon/plugins.toml` |
| [Starship](starship/starship.toml) | `~/.config/starship.toml` |
| [Atuin](atuin/config.toml) | `~/.atuin/config.toml` |
| [tmux](tmux/tmux.conf) | `~/.config/tmux/tmux.conf` |
| [Alacritty](alacritty/alacritty.toml) | `~/.config/alacritty/alacritty.toml` |
| [Neovim](nvim) | `~/.config/nvim/` 内の `init.lua`、`lua/`、`lsp/` |
| [Emacs](emacs) | `~/.emacs.d/` 内の `early-init.el`、`init.el`、`packages.el` |
| [VS Code](vscode)（任意） | macOS は `~/Library/Application Support/Code/User/`、Linux は `~/.config/Code/User/` |

- VS Code は `settings.json` と `keybindings.json` の両方を対象にします。既存の設定を優先し、自動マージはしません。VS Code 本体、拡張機能、Alacritty 本体、フォントは別途導入します。
- Emacs は `~/.emacs.d/` がなく XDG 形式の設定ディレクトリがある場合にそちらを使用します。Atuin も既存の `~/.config/atuin/config.toml` を確認します。
- 履歴、キャッシュ、Neovim の `lazy-lock.json`、Emacs の `custom.el` はローカルに残ります。プラグインのバージョンはマシン間で異なる場合があります。

## ローカル設定と任意のツール

トークンや API キーは Git の外にある `~/.config/zsh/secrets.zsh` に保存します。ファイルがある場合だけ zsh が読み込みます。別の端末では必要な値を個別に用意してください。

```bash
mkdir -p "$HOME/.config/zsh"
touch "$HOME/.config/zsh/secrets.zsh"
chmod 600 "$HOME/.config/zsh/secrets.zsh"
```

- Python の補完には Pyright（Node.js 導入後に `npm install -g pyright`）、Rust の補完には [rustup](https://rustup.rs/) と `rustup component add rust-analyzer` が必要です。Rust ツールチェーンは自動で変更しません。
- Docker、kubectl、mise、Go、Volta などの開発ツールは必要なものだけ別途導入してください。言語環境やバージョン管理ツールの設定は同期しません。
- tmux のコピーは macOS では `pbcopy`、Linux では利用できる場合に `wl-copy` または `xclip` を使います。SSH 先で GUI がない場合は tmux 内でコピー・貼り付けできます。
- Alacritty のフォントには JetBrainsMono Nerd Font Mono を指定しています。SSH 接続では手元の端末にフォントを入れます。

## 普段の操作

### zsh・tmux

初回の zsh 起動時に Sheldon がプラグインを取得します。Atuin の履歴はローカル保存です。以前の zsh 履歴を引き継ぐ場合のみ `atuin import zsh` を実行してください。

| 操作 | 内容 |
| --- | --- |
| `Ctrl+r` | Atuin で履歴検索。選択後に編集可能 |
| `Ctrl+t` | fzf でファイル名を挿入 |
| `Alt+c` または `Esc` → `c` | fzf でディレクトリ移動 |
| `z 名前` / `zi` | zoxide で移動 / 対話検索 |
| `Ctrl+g` → `\\` / `-` | tmux を左右 / 上下に分割 |

### Neovim

Neovim 0.11.3 以上を使用します。初回の `nvim` 起動時に lazy.nvim がプラグインを取得します。配色は Solarized Osaka Light です。更新は `:Lazy` で確認できます。

| キー | 操作 |
| --- | --- |
| `Space f f` / `Space f g` | ファイル / 文字列を検索 |
| `Ctrl+n` | ファイルツリーの表示切り替え |
| `Space r r` / `Space s l` | Python REPL の開閉 / 現在行を送信 |

### Emacs

`emacs -nw` で端末版、Mac では Emacs.app で GUI 版を起動します。配色は Solarized Light です。GUI の左 Option が Meta キーです。`C-c g` は Control と c を同時に押してから g を押します。

| キー | 操作 |
| --- | --- |
| `C-x C-f` / `C-x C-s` | ファイルを開く / 保存 |
| `C-x b` | バッファを切り替える |
| `C-c l` / `C-c g` | バッファ内 / プロジェクト内を検索 |
| `C-c e` | Eglot で言語サーバーに接続 |
| `M-x` | コマンドを検索して実行 |
| `C-g` / `C-x C-c` | キャンセル / 終了 |

パッケージを追加するときは [packages.el](emacs/packages.el) の一覧に追記し、`bash emacs/install.sh` を再実行します。既存パッケージの更新には `M-x list-packages` を使います。
