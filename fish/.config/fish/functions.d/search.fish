function search --description 'ripgrep, fichiers cachés inclus (hors .git)'
    rg --hidden --glob '!.git' $argv
end

function findfile --description 'fd, fichiers cachés inclus (hors .git)'
    fd --hidden --exclude .git $argv
end

function whichall --description 'Toutes les définitions d’une commande'
    type -a $argv
end
