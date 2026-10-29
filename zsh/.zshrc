eval "$(starship init zsh)"
eval "$(zoxide init zsh)"

eval "$(fnm env --use-on-cd)"

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

# Puts ~/.cargo/bin on PATH: the rustup toolchain shims plus anything from
# `cargo install`. rustup was installed with --no-modify-path so that this
# stays the single source of truth.
. "$HOME/.cargo/env"

# Session bus for zathura's synctex forward search (see the LaunchAgent in
# installation.txt). Without this, each jump from nvim opens a new window.
export DBUS_SESSION_BUS_ADDRESS="unix:path=$HOME/.dbus/session-socket"

alias ls='eza --icons -F -H --group-directories-first --git -1'
alias lsa='ls -a'
alias ll='ls -alF'
alias cd='z'
alias gs='git status'
alias ga='git add'
alias gaa='git add .'
alias gc='git commit -m'
alias cat='bat'
alias ff='fastfetch'
alias bonsai='cbonsai --life=80 -l -S'
alias c='clear'
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/ilves/.docker/completions $fpath)
autoload -Uz compinit
(( ${+_comps[docker]} )) || compinit
# End of Docker CLI completions
