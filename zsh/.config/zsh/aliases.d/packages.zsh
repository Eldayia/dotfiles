# pacman
alias pac='sudo pacman'
alias paci='sudo pacman -S'
alias pacr='sudo pacman -Rns'
alias pacu='sudo pacman -Syu'
alias pacs='pacman -Ss'
alias pacq='pacman -Qs'
alias orphans='pacman -Qtdq'

# yay
if (( $+commands[yay] )); then
    alias yi='yay -S'
    alias yu='yay -Syu'
    alias ys='yay -Ss'
    alias yr='yay -Rns'
fi
