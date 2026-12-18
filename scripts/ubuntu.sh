#!/bin/bash
# Invoked by install.sh, as the user who will own the dotfiles.
set -euo pipefail
arch=$(uname -m)
if [[ -r /etc/os-release ]]; then source /etc/os-release; fi
if [[ ${ID:-} != ubuntu ]] || ! dpkg --compare-versions "${VERSION_ID:-0}" ge 24.04; then
  echo "Requires Ubuntu 24.04 or newer. For other systems, use install.sh --links-only." >&2
  exit 1
fi
case "$arch" in
  x86_64) nvim_arch=x86_64; fzf_arch=amd64 ;;
  aarch64|arm64) arch=aarch64; nvim_arch=arm64; fzf_arch=arm64 ;;
  *) echo "Unsupported Linux CPU: $arch" >&2; exit 1 ;;
esac

apt_packages=()
need() {
  if ! command -v "$1" >/dev/null; then apt_packages+=("$2"); fi
}
need emacs emacs-nox
need rg ripgrep
need gpg gnupg
if [[ ! -s /etc/ssl/certs/ca-certificates.crt ]]; then apt_packages+=(ca-certificates); fi
if [[ ${1:-} != --emacs-only ]]; then
  need git git
  need curl curl
  need zsh zsh
  need tmux tmux
  need zoxide zoxide
  need python3 python3
  need tar tar
  need gzip gzip
fi
if (( ${#apt_packages[@]} )); then
  if (( EUID != 0 )) && ! command -v sudo >/dev/null; then
    echo "sudo is required to install missing packages: ${apt_packages[*]}" >&2
    exit 1
  fi
  as_root() {
    if (( EUID == 0 )); then "$@"; else sudo "$@"; fi
  }
  as_root apt-get -o Acquire::Retries=3 update -o APT::Update::Error-Mode=any
  as_root apt-get -o Acquire::Retries=3 install -y --no-install-recommends "${apt_packages[@]}"
fi
if [[ ${1:-} == --emacs-only ]]; then exit 0; fi

# Ubuntu 24.04 lacks these programs or provides versions too old for our configs.
bin="$HOME/.local/bin"
export PATH="$bin:$PATH"
export NVIM_LOG_FILE="${NVIM_LOG_FILE:-/dev/null}"
nvim_version=0.13.0
mkdir -p "$bin"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
fetch_tool() {
  local name=$1 release=$2 checksum=$3 archive="$tmp/$1.tar.gz" exe
  if [[ $arch == aarch64 ]]; then checksum=$4; fi
  if [[ -e "$bin/$name" || -L "$bin/$name" ]]; then
    echo "Keep existing $bin/$name; upgrade it manually." >&2
    exit 1
  fi
  echo "Installing $name for $arch"
  curl -fsSL --retry 3 "https://github.com/$release.tar.gz" -o "$archive"
  printf '%s  %s\n' "$checksum" "$archive" | sha256sum -c -
  mkdir "$tmp/$name"
  tar -xzf "$archive" -C "$tmp/$name"
  if [[ $name == nvim ]]; then
    # Keep the runtime tree next to the executable.
    local dir="$HOME/.local/opt/nvim-$nvim_version"
    mkdir -p "$HOME/.local/opt"
    if [[ ! -e "$dir" ]]; then mv "$tmp/nvim/nvim-linux-$nvim_arch" "$dir"; fi
    ln -s "$dir/bin/nvim" "$bin/nvim"
  else
    exe=$(find "$tmp/$name" -type f -name "$name" -print -quit)
    install -m 755 "$exe" "$bin/$name"
  fi
  "$bin/$name" --version >/dev/null
}

if ! command -v nvim >/dev/null || ! dpkg --compare-versions "$(nvim --version | awk 'NR==1 {print substr($2,2)}')" ge 0.11.3; then
  fetch_tool nvim "neovim/neovim/releases/download/v$nvim_version/nvim-linux-$nvim_arch" \
    c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0 \
    2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8
fi
if ! command -v fzf >/dev/null || ! fzf --zsh >/dev/null 2>&1; then
  fetch_tool fzf "junegunn/fzf/releases/download/v0.76.0/fzf-0.76.0-linux_$fzf_arch" \
    7eb7b8db41cd3d996979cc816e79221613aa841ab895943b4156fca44177d4a5 \
    1c392676742a34bbadbfd8d8b5223836016a6da9afdc35e6785e32d57d5e85b4
fi
if ! command -v sheldon >/dev/null; then
  fetch_tool sheldon "rossmacarthur/sheldon/releases/download/0.8.6/sheldon-0.8.6-$arch-unknown-linux-musl" \
    1903adbede5fbcac3037e21c8a0cee203f71192419408a44900028136e1b96e5 \
    166a334defa72bef306ca95a61eb2f2cf766beb55c8bb837be3188b21e401582
fi
if ! command -v starship >/dev/null; then
  fetch_tool starship "starship/starship/releases/download/v1.28.0/starship-$arch-unknown-linux-musl" \
    fbb1a6b10f148b0cc7a174601430d0f29b80df2a115f2ab2cfc3b1c744df0e04 \
    d29296faadd11db877086492dca0a3e8bb042ddaf9c3501323102a35ea20a499
fi
if ! command -v atuin >/dev/null; then
  fetch_tool atuin "atuinsh/atuin/releases/download/v18.29.0/atuin-$arch-unknown-linux-musl" \
    69b19c4b4eed11dcea413d1b43364cb0b31b649b9fc82ebd16d55b1f7e03eb74 \
    1bd68ef35b39188d004664b5a66227f7fe2c73b599fdf5b4dfca0589fccd7b3c
fi
