# --- Python -------------------------------------------------------------------
function venv --description 'Crée .venv et l’active'
    python -m venv .venv; and source .venv/bin/activate.fish
end

function va --description 'Active .venv'
    if test -f .venv/bin/activate.fish
        source .venv/bin/activate.fish
    else
        echo '.venv introuvable' >&2
        return 1
    end
end

# --- C ------------------------------------------------------------------------
function ccw --description 'Compile tous les .c du dossier courant avec -Wall -Wextra -Werror (args en plus passés au compilateur)'
    set -l srcs *.c
    if test (count $srcs) -eq 0
        echo 'ccw: aucun fichier .c dans le dossier courant' >&2
        return 1
    end
    cc -Wall -Wextra -Werror $argv $srcs
end

function ccr --description 'ccw puis ./a.out avec les arguments donnés'
    ccw; and ./a.out $argv
end
