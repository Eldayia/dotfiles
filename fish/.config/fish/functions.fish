function mkcd
    test (count $argv) -eq 1; or begin
        echo 'usage: mkcd <directory>' >&2
        return 1
    end
    mkdir -p -- $argv[1]; and cd -- $argv[1]
end

function backup
    test (count $argv) -eq 1; or begin
        echo 'usage: backup <file>' >&2
        return 1
    end
    cp -a -- $argv[1] "$argv[1].backup-$(date +%Y%m%d-%H%M%S)"
end

function venv
    python -m venv .venv; and source .venv/bin/activate.fish
end

function va
    if test -f .venv/bin/activate.fish
        source .venv/bin/activate.fish
    else
        echo '.venv introuvable' >&2
        return 1
    end
end

function croot
    set -l root (git rev-parse --show-toplevel 2>/dev/null); or begin
        echo 'Pas dans un dépôt Git.' >&2
        return 1
    end
    cd -- $root
end

function newrepo
    test (count $argv) -eq 1; or begin
        echo 'usage: newrepo <name>' >&2
        return 1
    end
    mkdir -p -- $argv[1]; and cd -- $argv[1]; and git init
end

function gclone
    test (count $argv) -eq 1; or begin
        echo 'usage: gclone <repository>' >&2
        return 1
    end
    git clone -- $argv[1]; or return
    set -l repo (string replace -r '\.git$' '' -- (path basename $argv[1]))
    cd -- $repo
end

function gitinfo
    git status --short --branch
    echo
    git log --oneline --decorate --graph -10
end

function serve
    set -l port 8000
    set -q argv[1]; and set port $argv[1]
    python -m http.server $port
end

function killport
    test (count $argv) -eq 1; or begin
        echo 'usage: killport <port>' >&2
        return 1
    end
    set -l processes (lsof -ti :$argv[1])
    if test (count $processes) -eq 0
        echo "Aucun processus sur le port $argv[1]"
        return 1
    end
    kill $processes
end

function search
    rg --hidden --glob '!.git' $argv
end

function findfile
    fd --hidden --exclude .git $argv
end

function mkscript
    test (count $argv) -eq 1; or begin
        echo 'usage: mkscript <name>' >&2
        return 1
    end
    printf '#!/usr/bin/env bash\n\nset -euo pipefail\n\n' >$argv[1]; or return
    chmod +x -- $argv[1]; and $EDITOR $argv[1]
end

function whichall
    type -a $argv
end

function y
    set -l temporary (mktemp -t yazi-cwd.XXXXXX); or return
    command yazi $argv --cwd-file=$temporary
    set -l result $status
    set -l directory (string collect < $temporary)
    command rm -f -- $temporary
    if test -n "$directory"; and test "$directory" != "$PWD"
        builtin cd -- $directory; or return
    end
    return $result
end

function qsync
    rsync -av --delete --exclude='.obsidian/' --exclude='.trash/' \
        $HOME/Workspace/42/notes/vault/Public \
        $HOME/Workspace/42/notes/42-notes/content/
end

function qserve
    qsync; or return
    cd $HOME/Workspace/42/notes/42-notes; and npx quartz build --serve
end

function qdeploy
    qsync; or return
    cd $HOME/Workspace/42/notes/42-notes; and npx quartz sync
end

function zj
    set -l session (path basename $PWD)
    set -q argv[1]; and set session $argv[1]
    if zellij list-sessions --short 2>/dev/null | string match -qx -- $session
        zellij attach $session
    else if set -q argv[2]
        zellij --session $session --new-session-with-layout $argv[2]
    else
        zellij attach -c $session
    end
end

function copyfile
    test (count $argv) -eq 1; or return 1
    fish_clipboard_copy <$argv[1]
end

function copypath
    pwd | fish_clipboard_copy
end

function copybuffer
    commandline | fish_clipboard_copy
end

function __dotfiles_tv
    set -l result (tv </dev/tty)
    if test $status -eq 0; and test -n "$result"
        commandline --insert -- (string escape -- $result)
    end
    commandline -f repaint
end
