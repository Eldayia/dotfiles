# Widgets de ligne de commande (liés dans keybindings.zsh)

# Alt+G : commandes favorites (même fichier que fish)
typeset -g _favorites_file="$HOME/.config/fish/favorites.txt"

_favorites_menu() {
    if [[ ! -f "$_favorites_file" ]]; then
        zle -M "Aucun favori configuré."
        return 1
    fi

    local selected
    selected="$(fzf \
        --height=50% \
        --layout=reverse \
        --border \
        --prompt='★ Favoris > ' \
        --header='Entrée : insérer | Échap : annuler' \
        < "$_favorites_file")"

    if [[ "$selected" == *' | '* ]]; then
        BUFFER="${selected#* | }"
        CURSOR=${#BUFFER}
    fi
    zle reset-prompt
}
zle -N _favorites_menu

# Alt+U : exécute la ligne en envoyant toute sa sortie sur haste
_haste_execute() {
    BUFFER+=' |& haste'
    zle accept-line
}
zle -N _haste_execute
