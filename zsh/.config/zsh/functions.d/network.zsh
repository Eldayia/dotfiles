# Serveur HTTP statique (port 8000 par défaut)
serve() {
    python -m http.server "${1:-8000}"
}

# Tue le processus qui écoute sur un port
killport() {
    [[ $# -eq 1 ]] || { echo "usage: killport <port>"; return 1 }
    local pid
    pid="$(lsof -ti :"$1")"
    if [[ -z "$pid" ]]; then
        echo "Aucun processus sur le port $1"
        return 1
    fi
    kill "$pid"
}
