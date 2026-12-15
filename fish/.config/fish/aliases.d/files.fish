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
alias hex hexyl

# Archives (ouch)
alias cx 'ouch compress'
alias dx 'ouch decompress'
alias lx 'ouch list'
alias extract 'ouch decompress'

# Navigation / transfert
alias md 'mkdir -p'
alias .. 'cd ..'
alias ... 'cd ../..'
alias ts termscp
