alias c clear
alias reload 'exec fish'
alias showpath 'printf "%s\n" $PATH' # `path` reste la commande native de fish

# « cmd --help » s'affiche coloré par bat (l'abréviation se déplie à la frappe)
command -q bat; and abbr -a --position anywhere -- --help '--help 2>&1 | bat --plain --language=help'
