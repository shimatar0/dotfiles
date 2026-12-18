#!/bin/bash
# No network, package managers or writes to the real home directory.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/test home"
unset ZDOTDIR XDG_CONFIG_HOME ATUIN_HOME ATUIN_CONFIG_DIR STARSHIP_CONFIG SHELDON_CONFIG_FILE NVIM_APPNAME
mkdir -p "$HOME"
cd "$tmp"

reject() {
  if bash "$root/install.sh" "$@" >"$tmp/log" 2>&1; then
    echo "Expected installer to reject $*" >&2
    exit 1
  fi
}

reject --check
[[ ! -e "$HOME/.config" ]]
mkdir -p "$HOME/.config/nvim/lua"
echo 'personal' >"$HOME/.config/nvim/lua/keep"
reject --links-only
grep -q 'Conflict' "$tmp/log"
[[ ! -e "$HOME/.zshrc" && -f "$HOME/.config/nvim/lua/keep" ]]
mv "$HOME/.config/nvim/lua" "$HOME/original"
echo 'personal' >"$HOME/.zshrc"
reject --links-only
[[ ! -L "$HOME/.zshrc" && $(cat "$HOME/.zshrc") == personal ]]
mv "$HOME/.zshrc" "$HOME/original/zshrc"

bash "$root/install.sh" --links-only
bash "$root/install.sh" --links-only >"$tmp/log"
[[ $(grep -c '^OK ' "$tmp/log") == 12 ]]
[[ "$HOME/.zshrc" -ef "$root/zsh/.zshrc" ]]
[[ "$HOME/.config/nvim/lua/config/lazy.lua" -ef "$root/nvim/lua/config/lazy.lua" ]]
[[ "$HOME/.config/nvim/lsp" -ef "$root/nvim/lsp" ]]
[[ "$HOME/.atuin/config.toml" -ef "$root/atuin/config.toml" ]]
[[ "$HOME/.emacs.d/init.el" -ef "$root/emacs/init.el" ]]

if [[ $(uname -s) == Darwin ]]; then code="$HOME/Library/Application Support/Code/User"; else code="$HOME/.config/Code/User"; fi
[[ ! -e "$code/settings.json" ]]
mkdir -p "$code"
echo '{}' >"$code/settings.json"
reject --links-only --with-vscode
[[ ! -L "$code/settings.json" && ! -e "$code/keybindings.json" ]]
mv "$code/settings.json" "$HOME/original/settings.json"
bash "$root/install.sh" --links-only --with-vscode >"$tmp/log"
[[ "$code/settings.json" -ef "$root/vscode/settings.json" && "$code/keybindings.json" -ef "$root/vscode/keybindings.json" ]]

export HOME="$tmp/fresh"
export XDG_CONFIG_HOME="$HOME/custom config"
mkdir -p "$XDG_CONFIG_HOME/emacs"
bash "$root/emacs/install.sh" --links-only >"$tmp/log"
[[ "$XDG_CONFIG_HOME/emacs/init.el" -ef "$root/emacs/init.el" && ! -e "$HOME/.zshrc" ]]
ln -s "$HOME/does-not-exist" "$HOME/.zshrc"
reject --links-only
[[ $(readlink "$HOME/.zshrc") == "$HOME/does-not-exist" ]]
echo "Link tests passed ($(uname -s))."
