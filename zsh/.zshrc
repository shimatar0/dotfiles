# alias
alias ls='ls --color=auto'
alias ll='ls -l'
alias la='ls -a'

alias zshrc='vi ~/.zshrc'
alias history='history -n -r 1'

alias dc='docker compose'
alias d='docker'

alias k='kubectl'
alias kn='kubectl config set-context --current --namespace '

alias py='python3'
alias vi='nvim'

alias anti='open -a Antigravity'

# history
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_dups
setopt share_history
setopt auto_pushd
setopt pushd_ignore_dups

# zsh-autosuggestions color
export TERM=xterm-256color

# plugins
eval "$(sheldon source)"

# golang
export PATH=$PATH:/usr/local/go/bin
export PATH=$PATH:$gopath/bin

# Rust
source $HOME/.cargo/env

# e.g. uv
export PATH="$HOME/.local/bin:$PATH"

# Added by Antigravity
export PATH="/Users/ka/.antigravity/antigravity/bin:$PATH"

# go env
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin

# Added by Antigravity
export PATH="/Users/shimataro/.antigravity/antigravity/bin:$PATH"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

if command -v mise >/dev/null; then
  eval "$(mise activate zsh)"
fi

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<

# Ctrl+T inserts paths, Alt+C changes directories.
if command -v fzf >/dev/null; then
  source <(fzf --zsh)
fi

if command -v zoxide >/dev/null; then
  eval "$(zoxide init zsh)"
fi

# Load after fzf so Atuin takes Ctrl+R when available.
if command -v atuin >/dev/null; then
  eval "$(atuin init zsh)"
fi

autoload -Uz add-zsh-hook
_reset_term_modes() {
  printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1015l'  # マウス
  printf '\e[<99u'                                         # kitty keyboard
}
add-zsh-hook precmd _reset_term_modes

# Local credentials
if [[ -r "$HOME/.config/zsh/secrets.zsh" ]]; then
  source "$HOME/.config/zsh/secrets.zsh"
fi
