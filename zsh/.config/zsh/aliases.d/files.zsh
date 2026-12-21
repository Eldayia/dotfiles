# Listing (eza)
alias ls='eza --icons=auto --group-directories-first'
alias l='eza --icons=always --group-directories-first'
alias ll='eza -lah --icons=always --git --group-directories-first'
alias la='eza -a --icons=always --group-directories-first'
alias lt='eza --tree --level=2 --icons=always --group-directories-first'
alias ltt='eza --tree --level=3 --icons=always --group-directories-first'

# Lecture
alias cat='bat --paging=never'
alias catp='bat'
alias mdr='glow'
(( $+commands[hexyl] )) && alias hex='hexyl'
(( $+commands[jless] )) && alias json='jless'

# Archives (ouch) ; « extract » vient du plugin Oh My Zsh
if (( $+commands[ouch] )); then
    alias cx='ouch compress'
    alias dx='ouch decompress'
    alias lx='ouch list --tree'
fi

# Corbeille (trash-cli) : récupérable, contrairement à rm
if (( $+commands[trash-put] )); then
    alias del='trash-put'
    alias trl='trash-list'
    alias trr='trash-restore'
    alias tre='trash-empty'
fi

# bat-extras
if (( $+commands[batgrep] )); then
    alias bgrep='batgrep'
    alias bdiff='batdiff'
fi

# Transfert
alias ts='termscp'
