# Zellij : attache ou crée une session (nom du dossier par défaut)
# usage: zj [session] [layout]
zj() {
    local session="${1:-${PWD:t}}"
    local layout="${2:-}"

    if zellij list-sessions --short 2>/dev/null | grep -Fxq "$session"; then
        zellij attach "$session"
    elif [[ -n "$layout" ]]; then
        zellij --session "$session" --new-session-with-layout "$layout"
    else
        zellij attach -c "$session"
    fi
}
