# ripgrep, fichiers cachés inclus (hors .git)
search() {
    rg --hidden --glob '!.git' "$@"
}

# fd, fichiers cachés inclus (hors .git)
findfile() {
    fd --hidden --exclude .git "$@"
}

# Toutes les définitions d'une commande
whichall() {
    whence -a "$1"
}
