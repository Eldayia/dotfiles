# Crée .venv et l'active
venv() {
    python -m venv .venv || return
    source .venv/bin/activate
}

# Active .venv
va() {
    if [[ -f .venv/bin/activate ]]; then
        source .venv/bin/activate
    else
        echo ".venv introuvable"
        return 1
    fi
}

# Compile tous les .c du dossier courant avec -Wall -Wextra -Werror
# (arguments en plus passés au compilateur)
ccw() {
    local -a srcs=( *.c(N) )
    (( ${#srcs} )) || { echo 'ccw: aucun fichier .c dans le dossier courant' >&2; return 1 }
    cc -Wall -Wextra -Werror "$@" "${srcs[@]}"
}

# ccw puis ./a.out avec les arguments donnés
ccr() {
    ccw && ./a.out "$@"
}
