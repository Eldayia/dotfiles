# --- Kali (VM libvirt « kali », joignable en SSH sous l'hôte « kali ») -----------

# Démarrer Kali et attendre SSH
kali-up() {
    local vm=kali uri=qemu:///system host=kali state deadline

    state="$(LC_ALL=C virsh -q -c "$uri" domstate "$vm")" || return 1
    state="${${state##[[:space:]]#}%%[[:space:]]#}"

    case "$state" in
        running)
            echo "Kali est déjà démarrée." ;;
        'shut off')
            echo "Démarrage de Kali..."
            virsh -c "$uri" start "$vm" || return 1 ;;
        paused)
            echo "Reprise de Kali..."
            virsh -c "$uri" resume "$vm" || return 1 ;;
        *)
            echo "État inattendu : ${(q)state}"
            return 1 ;;
    esac

    echo "Attente du serveur SSH..."

    deadline=$(( $(date +%s) + 120 ))

    while (( $(date +%s) < deadline )); do
        if timeout 4s ssh \
            -o BatchMode=yes \
            -o ConnectTimeout=2 \
            -o StrictHostKeyChecking=yes \
            -T "$host" true >/dev/null 2>&1
        then
            echo
            print -P '%F{green}Kali est prête !%f'
            return 0
        fi
        printf '.'
        sleep 2
    done

    echo
    print -P '%F{red}Impossible de joindre Kali en SSH.%f'
    return 1
}

# Démarrer et accéder à Kali
kali() {
    kali-up || return 1
    ssh kali "$@"
}

# --- Logs de challenges ------------------------------------------------------------

# Session Kali enregistrée, avec une copie nettoyée des séquences ANSI
cyberlog() {
    (( $# == 1 )) || { echo "Usage : cyberlog nom-du-challenge"; return 1 }

    local room="$1"
    [[ "$room" =~ '^[a-zA-Z0-9][a-zA-Z0-9_-]*$' ]] || { echo "Nom de challenge invalide"; return 1 }

    local timestamp dir raw clean ssh_status
    timestamp="$(date +%Y-%m-%d_%H-%M-%S)"
    dir="$HOME/Workspace/Cyber/CyberLogs/TryHackMe/$room"
    raw="$dir/$timestamp.log"
    clean="$dir/$timestamp.txt"

    mkdir -p "$dir" || return 1
    chmod 700 "$dir"

    echo "Challenge : $room"
    echo "Enregistrement : $raw"

    kali-up || return 1

    script -q -f -e -c "ssh kali" "$raw"
    ssh_status=$?

    [[ -f "$raw" ]] || { echo "Aucun enregistrement généré"; return 1 }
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
    ' "$raw" > "$clean" || { echo "Échec du nettoyage : log original conservé"; return 1 }

    chmod 600 "$clean"

    echo
    print -P '%F{green}Session enregistrée et nettoyée !%f'
    echo "Original : $raw"
    echo "Nettoyé  : $clean"

    return $ssh_status
}
