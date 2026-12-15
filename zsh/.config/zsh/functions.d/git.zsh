# Va à la racine du dépôt Git
croot() {
    local root
    root="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "Pas dans un dépôt Git."; return 1 }
    cd "$root"
}

# Crée un dossier et y initialise un dépôt
newrepo() {
    [[ $# -eq 1 ]] || { echo "usage: newrepo <name>"; return 1 }
    mkdir -p "$1" || return
    cd "$1" || return
    git init
}

# Clone un dépôt et y entre
gclone() {
    [[ $# -eq 1 ]] || { echo "usage: gclone <repository>"; return 1 }
    git clone "$1" || return
    local repo="${1:t}"
    cd "${repo%.git}"
}

# Statut + 10 derniers commits
gitinfo() {
    git status --short --branch
    echo
    git log --oneline --decorate --graph -10
}
