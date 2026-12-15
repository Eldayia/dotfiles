function zj --description 'Zellij : attache ou crée une session (nom du dossier par défaut) [session] [layout]'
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
