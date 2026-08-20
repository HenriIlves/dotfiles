eval "$(starship init zsh)"
eval "$(zoxide init zsh)"

eval "$(fnm env --use-on-cd)"

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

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
