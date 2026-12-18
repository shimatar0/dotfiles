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

if [[ $OSTYPE == darwin* ]]; then
  alias anti='open -a Antigravity'
fi

# history
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_dups
setopt share_history
setopt auto_pushd
setopt pushd_ignore_dups

# Set PATH before loading plugins, including in non-login terminal sessions.
typeset -U path fpath
if [[ $OSTYPE == darwin* && -d /opt/homebrew/bin ]]; then
  path+=(/opt/homebrew/bin /opt/homebrew/sbin)
fi
if [[ -r "$HOME/.cargo/env" ]]; then
  source "$HOME/.cargo/env"
fi
export GOPATH="${GOPATH:-$HOME/go}"
path=("$HOME/.local/bin" "$HOME/.opencode/bin" "$HOME/.antigravity/antigravity/bin"
      "$HOME/.volta/bin" $path /usr/local/go/bin "$GOPATH/bin")

if command -v sheldon >/dev/null; then
  eval "$(sheldon source)"
fi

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
  source <(fzf --zsh 2>/dev/null)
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
