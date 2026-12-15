# Crée un dossier et y entre
mkcd() {
    [[ $# -eq 1 ]] || { echo "usage: mkcd <directory>"; return 1 }
    mkdir -p -- "$1" && cd -- "$1"
}

# Copie horodatée d'un fichier
backup() {
    [[ $# -eq 1 ]] || { echo "usage: backup <file>"; return 1 }
    cp -a -- "$1" "$1.backup-$(date +%Y%m%d-%H%M%S)"
}

# Crée un script bash exécutable et l'ouvre
mkscript() {
    [[ $# -eq 1 ]] || { echo "usage: mkscript <name>"; return 1 }
    command cat > "$1" <<'SCRIPT'
#!/usr/bin/env bash

set -euo pipefail

SCRIPT
    chmod +x "$1"
    "${EDITOR:-nvim}" "$1"
}

# Yazi, en gardant le dossier choisi à la sortie
y() {
    local tmp cwd result
    tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
    command yazi "$@" --cwd-file="$tmp"
    result=$?
    cwd="$(command cat -- "$tmp")"
    command rm -f -- "$tmp"
    if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
        builtin cd -- "$cwd" || return
    fi
    return "$result"
}
