function mkcd --description 'Crée un dossier et y entre'
    test (count $argv) -eq 1; or begin
        echo 'usage: mkcd <directory>' >&2
        return 1
    end
    mkdir -p -- $argv[1]; and cd -- $argv[1]
end

function backup --description 'Copie horodatée d’un fichier'
    test (count $argv) -eq 1; or begin
        echo 'usage: backup <file>' >&2
        return 1
    end
    cp -a -- $argv[1] "$argv[1].backup-$(date +%Y%m%d-%H%M%S)"
end

function mkscript --description 'Crée un script bash exécutable et l’ouvre'
    test (count $argv) -eq 1; or begin
        echo 'usage: mkscript <name>' >&2
        return 1
    end
    printf '#!/usr/bin/env bash\n\nset -euo pipefail\n\n' >$argv[1]; or return
    chmod +x -- $argv[1]; and $EDITOR $argv[1]
end

function y --description 'Yazi, en gardant le dossier choisi à la sortie'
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
