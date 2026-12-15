function croot --description 'Va à la racine du dépôt Git'
    set -l root (git rev-parse --show-toplevel 2>/dev/null); or begin
        echo 'Pas dans un dépôt Git.' >&2
        return 1
    end
    cd -- $root
end

function newrepo --description 'Crée un dossier et y initialise un dépôt'
    test (count $argv) -eq 1; or begin
        echo 'usage: newrepo <name>' >&2
        return 1
    end
    mkdir -p -- $argv[1]; and cd -- $argv[1]; and git init
end

function gclone --description 'Clone un dépôt et y entre'
    test (count $argv) -eq 1; or begin
        echo 'usage: gclone <repository>' >&2
        return 1
    end
    git clone -- $argv[1]; or return
    set -l repo (string replace -r '\.git$' '' -- (path basename $argv[1]))
    cd -- $repo
end

function gitinfo --description 'Statut + 10 derniers commits'
    git status --short --branch
    echo
    git log --oneline --decorate --graph -10
end
