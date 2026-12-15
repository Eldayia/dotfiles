function serve --description 'Serveur HTTP statique (port 8000 par défaut)'
    set -l port 8000
    set -q argv[1]; and set port $argv[1]
    python -m http.server $port
end

function killport --description 'Tue les processus qui écoutent sur un port'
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
