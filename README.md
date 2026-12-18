# dotfiles

## Emacs（macOS）

Homebrew を用意し、リポジトリ直下で `bash emacs/install.sh` を実行します。
Mac 版 GNU Emacs、ripgrep、未導入の Emacs パッケージをセットアップします。
通常の起動時にはパッケージの更新確認を行いません。

初期化ファイルは `~/.emacs.d/` にシンボリックリンクで配置します。
既に XDG 形式の設定ディレクトリだけがある場合はそちらを使います。
既存の初期化ファイルと競合した場合は上書きせずに停止します。

| ファイル | 内容 |
| --- | --- |
| [early-init.el](emacs/early-init.el) | 起動時のウィンドウと背景色 |
| [init.el](emacs/init.el) | Solarized Light、キーバインド、補完、Eglot |
| [packages.el](emacs/packages.el) | パッケージ一覧とインストール処理 |

アプリから Emacs を起動するか、ターミナルで `emacs -nw` を実行します。
GUI では左 Option が Meta キーです。`C-c g` は Control と c を同時に押してから g を押します。

| キー | 操作 |
| --- | --- |
| `C-x C-f` | ファイルを開く |
| `C-x C-s` | 保存 |
| `C-x b` | バッファを切り替える |
| `C-c l` | 現在のバッファ内を検索 |
| `C-c g` | ripgrep でプロジェクト内を検索 |
| `C-c e` | Eglot で言語サーバーに接続（Python は Pyright が必要） |
| `M-x` | コマンドを検索して実行 |
| `C-g` | 操作をキャンセル |

パッケージを追加する場合は `packages.el` の一覧に追記し、`bash emacs/install.sh` を再実行します。
既存パッケージの更新には `M-x list-packages` を使います。
