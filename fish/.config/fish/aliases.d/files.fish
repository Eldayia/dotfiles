# Listing (eza)
alias ls 'eza --icons=auto --group-directories-first'
alias l 'eza --icons=always --group-directories-first'
alias ll 'eza -lah --icons=always --git --group-directories-first'
alias la 'eza -a --icons=always --group-directories-first'
alias lt 'eza --tree --level=2 --icons=always --group-directories-first'
alias ltt 'eza --tree --level=3 --icons=always --group-directories-first'

# Lecture
alias bat 'bat --paging=never'
alias catp 'command bat'
alias mdr glow
command -q hexyl; and alias hex hexyl
command -q jless; and alias json jless

# Archives (ouch)
if command -q ouch
    alias cx 'ouch compress'
    alias dx 'ouch decompress'
    alias lx 'ouch list --tree'
    alias extract 'ouch decompress'
end

# Corbeille (trash-cli) : récupérable, contrairement à rm
if command -q trash-put
    alias del trash-put
    alias trl trash-list
    alias trr trash-restore
    alias tre trash-empty
end

# bat-extras
if command -q batgrep
    alias bgrep batgrep
    alias bdiff batdiff
end

# Navigation / transfert
alias md 'mkdir -p'
alias .. 'cd ..'
alias ... 'cd ../..'
alias ts termscp
