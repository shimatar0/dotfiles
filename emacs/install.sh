#!/bin/bash
set -eu

src=$(cd "$(dirname "$0")" && pwd)
dest="$HOME/.emacs.d"
if [ ! -d "$dest" ] && [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/emacs" ]; then
  dest="${XDG_CONFIG_HOME:-$HOME/.config}/emacs"
fi

for file in "$HOME/.emacs" "$HOME/.emacs.el" "$dest/init.elc" "$dest/early-init.elc"; do
  if [ -e "$file" ]; then
    echo "Existing Emacs startup file needs review: $file" >&2
    exit 1
  fi
done

files=(early-init.el init.el packages.el)
for file in "${files[@]}"; do
  if [[ -e "$dest/$file" || -L "$dest/$file" ]] && [[ ! "$src/$file" -ef "$dest/$file" ]]; then
    echo "Keeping existing file: $dest/$file" >&2
    exit 1
  fi
done

emacs=/Applications/Emacs.app/Contents/MacOS/Emacs
if [ ! -x "$emacs" ]; then
  brew install --cask emacs-app
fi
if ! command -v rg >/dev/null; then
  brew install ripgrep
fi

mkdir -p "$dest"
"$emacs" -Q --batch --init-directory="$dest" -l "$src/packages.el" -f dotfiles-install-packages
for file in "${files[@]}"; do
  if [ ! -e "$dest/$file" ]; then
    ln -s "$src/$file" "$dest/$file"
  fi
done
