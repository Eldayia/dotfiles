# --- Kali (VM libvirt « kali », joignable en SSH sous l'hôte « kali ») -----------
function kali-up --description "Démarrer Kali et attendre SSH"
    set -l vm kali
    set -l uri "qemu:///system"
    set -l host kali

    set -l state "$(env LC_ALL=C virsh -q -c "$uri" domstate "$vm")"
    or return 1

    set state (string trim -- "$state")

    switch "$state"
        case running
            echo "Kali est déjà démarrée."

        case 'shut off'
            echo "Démarrage de Kali..."
            virsh -c "$uri" start "$vm"
            or return 1

        case paused
            echo "Reprise de Kali..."
            virsh -c "$uri" resume "$vm"
            or return 1

        case '*'
            echo "État inattendu : "(string escape -- "$state")
            return 1
    end

    echo "Attente du serveur SSH..."

    set -l deadline (math (date +%s) + 120)

    while test (date +%s) -lt $deadline
        if timeout 4s ssh \
                -o BatchMode=yes \
                -o ConnectTimeout=2 \
                -o StrictHostKeyChecking=yes \
                -T "$host" true >/dev/null 2>&1

            echo ""
            set_color green
            echo "Kali est prête !"
            set_color normal
            return 0
        end

        printf "."
        sleep 2
    end

    echo ""
    set_color red
    echo "Impossible de joindre Kali en SSH."
    set_color normal

    return 1
end

function kali --description "Démarrer et accéder à Kali"
    kali-up; or return 1
    ssh kali $argv
end

# --- Logs de challenges ------------------------------------------------------------
function cyberlog --description "Session Kali avec logs nettoyés"
    if test (count $argv) -ne 1
        echo "Usage : cyberlog nom-du-challenge"
        return 1
    end

    set -l room $argv[1]

    if not string match -rq '^[a-zA-Z0-9][a-zA-Z0-9_-]*$' -- "$room"
        echo "Nom de challenge invalide"
        return 1
    end

    set -l timestamp (date +%Y-%m-%d_%H-%M-%S)
    set -l dir "$HOME/Workspace/Cyber/CyberLogs/TryHackMe/$room"
    set -l raw "$dir/$timestamp.log"
    set -l clean "$dir/$timestamp.txt"

    mkdir -p "$dir"; or return 1
    chmod 700 "$dir"

    echo "Challenge : $room"
    echo "Enregistrement : $raw"

    kali-up; or return 1

    script -q -f -e -c "ssh kali" "$raw"
    set -l ssh_status $status

    if not test -f "$raw"
        echo "Aucun enregistrement généré"
        return 1
    end

    chmod 600 "$raw"

    # Nettoyage des séquences ANSI et caractères de contrôle
    perl -pe '
        s{\x1b\][^\x07\x1b]*(?:\x07|\x1b\x5c)}{}g;
        s{\x1b\[[0-?]*[ -/]*[@-~]}{}g;
        s{\x1b[@-_]}{}g;
        s/\r\n/\n/g;
        s/\r/\n/g;
        1 while s/[^\x08\n]\x08//g;
        s/[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]//g;
    ' "$raw" >"$clean"

    if test $status -ne 0
        echo "Échec du nettoyage : log original conservé"
        return 1
    end

    chmod 600 "$clean"

    echo ""
    set_color green
    echo "Session enregistrée et nettoyée !"
    set_color normal

    echo "Original : $raw"
    echo "Nettoyé  : $clean"

    return $ssh_status
end
