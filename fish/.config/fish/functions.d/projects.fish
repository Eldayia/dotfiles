# Projet courant, partagé entre fish et zsh via un fichier d'état
set -g __current_project_file (set -q XDG_STATE_HOME; and echo $XDG_STATE_HOME; or echo $HOME/.local/state)/current-project

function sproj --description 'Définit le dossier courant comme projet courant'
    mkdir -p (path dirname $__current_project_file); or return
    printf '%s\n' $PWD >$__current_project_file; or return
    set -Ux CURRENT_PROJECT $PWD
end

function proj --description 'Va au projet courant (défini avec sproj)'
    set -l dir
    test -r $__current_project_file; and set dir (string collect <$__current_project_file)
    test -n "$dir"; or set dir $CURRENT_PROJECT
    test -n "$dir"; or begin
        echo 'Aucun projet défini (sproj).' >&2
        return 1
    end
    cd -- $dir
end

function 42j --description 'Va au site ft_journey'
    set -l site $HOME/Workspace/personal/sites/ft_journey
    set -q 42_SITE; and set site $42_SITE
    cd -- $site
end
