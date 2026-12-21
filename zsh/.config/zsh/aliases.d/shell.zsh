alias c='clear'
alias reload='exec zsh'
alias path='print -l $path'
alias showpath='print -l $path'

# « cmd --help » s'affiche coloré par bat (alias global, invisible à la frappe)
(( $+commands[bat] )) && alias -g -- --help='--help 2>&1 | bat --plain --language=help'
