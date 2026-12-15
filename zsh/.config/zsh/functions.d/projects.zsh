# Projet courant, partagé entre fish et zsh via un fichier d'état
typeset -g _current_project_file="${XDG_STATE_HOME:-$HOME/.local/state}/current-project"

# Définit le dossier courant comme projet courant
sproj() {
    mkdir -p -- "${_current_project_file:h}" || return
    print -r -- "$PWD" >| "$_current_project_file" || return
    export CURRENT_PROJECT="$PWD"
}

# Va au projet courant (défini avec sproj)
proj() {
    local dir
    [[ -r "$_current_project_file" ]] && dir="$(<"$_current_project_file")"
    dir="${dir:-$CURRENT_PROJECT}"
    [[ -n "$dir" ]] || { echo "Aucun projet défini (sproj)." >&2; return 1 }
    cd -- "$dir"
}

# Va au site ft_journey
42j() {
    cd -- "$HOME/Workspace/personal/sites/ft_journey"
}
