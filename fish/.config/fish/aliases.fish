alias v nvim
alias n nvim
alias vi nvim
alias vim nvim
alias fishrc 'nvim ~/.config/fish/config.fish'
alias fishconfig 'nvim ~/.config/fish'
alias zshrc 'nvim ~/.zshrc'
alias zshconfig 'nvim ~/.config/zsh'

alias l 'eza --icons=always --group-directories-first'
alias ll 'eza -lah --icons=always --git --group-directories-first'
alias la 'eza -a --icons=always --group-directories-first'
alias lt 'eza --tree --level=2 --icons=always --group-directories-first'
alias ltt 'eza --tree --level=3 --icons=always --group-directories-first'
alias bat 'bat --paging=never'

alias top btop
alias disk duf
alias usage dust
alias processes procs
alias ports 'ss -tulpn'
alias iplocal 'ip -brief address'
alias ff fastfetch
alias up topgrade
alias bw 'sudo bandwhich'
alias trip 'sudo trip'
alias watch viddy
alias pq pueue
alias mdr glow
alias hex hexyl
alias cx 'ouch compress'
alias dx 'ouch decompress'
alias lx 'ouch list'
alias extract 'ouch decompress'
alias j just

alias g git
alias ga 'git add'
alias gaa 'git add --all'
alias gb 'git branch'
alias gc 'git commit -v'
alias gcmsg 'git commit -m'
alias gco 'git checkout'
alias gcb 'git checkout -b'
alias gst 'git status'
alias gss 'git status --short'
alias gp 'git push'
alias gpl 'git pull'
alias gf 'git fetch'
alias lg lazygit
alias gd 'git diff'
alias gds 'git diff --staged'
alias gl 'git log --oneline --graph --decorate'
alias groot croot

alias pac 'sudo pacman'
alias paci 'sudo pacman -S'
alias pacr 'sudo pacman -Rns'
alias pacu 'sudo pacman -Syu'
alias pacs 'pacman -Ss'
alias pacq 'pacman -Qs'
alias orphans 'pacman -Qtdq'
if command -q yay
    alias yi 'yay -S'
    alias yu 'yay -Syu'
    alias ys 'yay -Ss'
    alias yr 'yay -Rns'
end

alias d docker
alias dc 'docker compose'
alias dps 'docker ps'
alias dpa 'docker ps -a'
alias di 'docker images'
alias dex 'docker exec -it'
alias dlogs 'docker logs -f'
alias py python
alias pip 'python -m pip'
alias c clear
alias reload 'exec fish'
alias showpath 'printf "%s\n" $PATH'
alias bt btop
alias ld lazydocker
alias ts termscp
alias md 'mkdir -p'
alias .. 'cd ..'
alias ... 'cd ../..'

if test "$TERM" = xterm-kitty
    alias icat 'kitten icat'
    alias kdiff 'kitten diff'
    alias kssh 'kitten ssh'
    alias kthemes 'kitten themes'
end
