#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd -P)
os=$(uname -s)
config=${XDG_CONFIG_HOME:-$HOME/.config}
export PATH="$HOME/.local/bin:$PATH"
export NVIM_LOG_FILE="${NVIM_LOG_FILE:-/dev/null}"
mode=install
vscode=false
emacs_only=false
for arg in "$@"; do
  case "$arg" in
    --check) mode=check ;;
    --links-only) if [[ $mode != check ]]; then mode=links; fi ;;
    --with-vscode) vscode=true ;;
    --emacs-only) emacs_only=true ;;
    --help|-h)
      echo "Usage: bash install.sh [--check | --links-only] [--with-vscode] [--emacs-only]"
      exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

case "$os" in
  Darwin)
    code="$HOME/Library/Application Support/Code/User"
    if ! command -v brew >/dev/null && [[ -x /opt/homebrew/bin/brew ]]; then
      export PATH="/opt/homebrew/bin:$PATH"
    fi ;;
  Linux) code="$config/Code/User" ;;
  *) echo "Unsupported platform: $os" >&2; exit 1 ;;
esac

emacs_dir="$HOME/.emacs.d"
if [[ ! -d "$emacs_dir" && -d "$config/emacs" ]]; then emacs_dir="$config/emacs"; fi
atuin_dir="${ATUIN_CONFIG_DIR:-${ATUIN_HOME:-$HOME/.atuin}}"
if [[ -z ${ATUIN_CONFIG_DIR:-} && -z ${ATUIN_HOME:-} && ! -e "$atuin_dir/config.toml" && -e "$config/atuin/config.toml" ]]; then
  atuin_dir="$config/atuin"
fi
nvim_dir="$config/${NVIM_APPNAME:-nvim}"
# alacritty.toml imports this path explicitly, even with XDG_CONFIG_HOME set.
theme="$HOME/.config/alacritty/themes/themes/duskfox.toml"

# Check all destinations before installing anything. Never replace user files.
missing=0
errors=0
sources=()
targets=()
link_file() {
  local src="$root/$1" dest="$2"
  if [[ ! -e "$src" ]]; then
    echo "Missing source: $src" >&2
    errors=1
  elif [[ -L "$dest" && "$src" -ef "$dest" ]]; then
    echo "OK       $dest"
  elif [[ -e "$dest" || -L "$dest" ]]; then
    echo "Conflict $dest (expected link to $src)" >&2
    errors=1
  else
    echo "Missing  $dest"
    missing=1
    sources+=("$src")
    targets+=("$dest")
  fi
}

if ! $emacs_only; then
  link_file zsh/.zshrc "${ZDOTDIR:-$HOME}/.zshrc"
  link_file sheldon/plugins.toml "${SHELDON_CONFIG_FILE:-$config/sheldon/plugins.toml}"
  link_file starship/starship.toml "${STARSHIP_CONFIG:-$config/starship.toml}"
  link_file atuin/config.toml "$atuin_dir/config.toml"
  link_file tmux/tmux.conf "$config/tmux/tmux.conf"
  link_file alacritty/alacritty.toml "$config/alacritty/alacritty.toml"
  for file in init.lua lua lsp; do link_file "nvim/$file" "$nvim_dir/$file"; done
  if [[ -e "$HOME/.tmux.conf" && ! "$HOME/.tmux.conf" -ef "$root/tmux/tmux.conf" ]]; then
    echo "Notice: ~/.tmux.conf may override the tmux config." >&2
  fi
fi
for file in "$HOME/.emacs" "$HOME/.emacs.el" "$emacs_dir/init.elc" "$emacs_dir/early-init.elc"; do
  if [[ -e "$file" ]]; then echo "Conflicting Emacs startup file: $file" >&2; errors=1; fi
done
for file in early-init.el init.el packages.el; do link_file "emacs/$file" "$emacs_dir/$file"; done
for file in settings.json keybindings.json; do
  if $vscode; then
    link_file "vscode/$file" "$code/$file"
  elif [[ $mode == check && $emacs_only == false && ! "$root/vscode/$file" -ef "$code/$file" ]]; then
    echo "Optional $code/$file (not linked)"
  fi
done

if [[ $mode == check ]]; then
  commands=(emacs rg)
  if ! $emacs_only; then commands+=(zsh sheldon starship tmux fzf zoxide atuin nvim git); fi
  for cmd in "${commands[@]}"; do
    if ! command -v "$cmd" >/dev/null; then echo "Missing command: $cmd"; missing=1; fi
  done
  if ! $emacs_only; then
    if command -v nvim >/dev/null && ! nvim --version | awk -F '[ .v]' '
      NR == 1 { ok = $3 > 0 || $4 > 11 || ($4 == 11 && $5 >= 3) }
      END { exit !ok }'; then
      echo "Upgrade Neovim to 0.11.3 or newer."; missing=1
    fi
    if command -v fzf >/dev/null && ! fzf --zsh >/dev/null 2>&1; then
      echo "Upgrade fzf to a version with --zsh."; missing=1
    fi
    if [[ ! -s "$theme" ]]; then echo "Optional Alacritty theme missing: $theme"; fi
    if ! command -v pyright-langserver >/dev/null; then echo "Optional: pyright-langserver not found"; fi
    if ! command -v rust-analyzer >/dev/null || ! rust-analyzer --version >/dev/null 2>&1; then
      echo "Optional: rust-analyzer unavailable"
    fi
  fi
  exit $((errors || missing))
fi
if (( errors )); then echo "Resolve conflicting paths first. No changes made." >&2; exit 1; fi

if [[ $mode == install ]]; then
  if [[ $os == Darwin ]]; then
    if ! command -v brew >/dev/null; then echo "Install Homebrew first." >&2; exit 1; fi
    if [[ ! -x /Applications/Emacs.app/Contents/MacOS/Emacs ]]; then brew install --cask emacs-app; fi
    emacs=/Applications/Emacs.app/Contents/MacOS/Emacs
    if ! command -v rg >/dev/null; then brew install ripgrep; fi
    if ! $emacs_only; then
      for cmd in sheldon starship tmux fzf zoxide atuin nvim; do
        if ! command -v "$cmd" >/dev/null; then brew install "${cmd/nvim/neovim}"; fi
      done
    fi
  else
    if $emacs_only; then
      bash "$root/scripts/ubuntu.sh" --emacs-only
    else
      bash "$root/scripts/ubuntu.sh"
    fi
    emacs=emacs
  fi

  if ! $emacs_only && [[ ! -e "$theme" && ! -L "$theme" ]]; then
    mkdir -p "$(dirname "$theme")"
    theme_tmp=$(mktemp)
    trap 'rm -f "$theme_tmp"' EXIT
    curl -fsSL --retry 3 'https://raw.githubusercontent.com/alacritty/alacritty-theme/59a96ef4c734f97a1aadaa619b31cc1ca90a0fbc/themes/duskfox.toml' -o "$theme_tmp"
    if [[ $os == Darwin ]]; then hash=$(shasum -a 256 "$theme_tmp"); else hash=$(sha256sum "$theme_tmp"); fi
    [[ ${hash%% *} == 482435febea5dd336f99e63a025fad32d5b4206699d77ffa865288afc39c14a2 ]] || { echo "Alacritty theme checksum mismatch." >&2; exit 1; }
    mv "$theme_tmp" "$theme"
  fi

  mkdir -p -m 700 "$emacs_dir"
  "$emacs" -Q --batch --init-directory="$emacs_dir" -l "$root/emacs/packages.el" -f dotfiles-install-packages
fi

if ! $emacs_only; then mkdir -p -m 700 "$atuin_dir"; fi
if (( missing )); then
  for i in "${!targets[@]}"; do
    dest=${targets[$i]}
    mkdir -p "$(dirname "$dest")"
    ln -s "${sources[$i]}" "$dest"
    echo "Linked   $dest"
  done
fi
echo "Dotfiles ready."
