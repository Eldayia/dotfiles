#!/usr/bin/env bash
# Hook PreToolUse (Bash) : bloque les commandes qui modifient un système, y compris
# dans `ssh hôte '…'`. Utilisé par les agents de diagnostic (infra-doctor).
# C'est un filet de sécurité par motifs, pas un bac à sable.
set -u

cmd=$(jq -er '.tool_input.command // ""') || { echo "Bloqué : entrée du hook illisible." >&2; exit 2; }

deny() {
    echo "Bloqué (agent en lecture seule) : $1. Propose la commande dans ton rapport au lieu de l'exécuter." >&2
    exit 2
}
match() { grep -qP -- "$1" <<<"$cmd"; }

# Position de commande : début, après un séparateur, un guillemet ouvrant (ssh '…'),
# un mot-clé shell, sudo/xargs/env, ou `docker exec conteneur`.
pos='(?:^|[;&|({`"'"'"'\n]|\$\(|\b(?:do|then|else|xargs|env|nohup|time|command)\s|\bsudo\s(?:-\S+\s+)*|-exec(?:dir)?\s|\bexec\s+(?:-\S+\s+)*[\w.-]+\s)\s*(?:/\S*/)?'

match "${pos}(?:rm|rmdir|mv|cp|dd|shred|truncate|mkfs\S*|fallocate|chown|chmod|chattr|ln|tee|install|kill|pkill|killall|reboot|shutdown|poweroff|halt|mkswap|swapon\s+[^-\s]\S*|swapoff|mount\s+(?!-l\b)[^|;&\s]\S*|umount|useradd|userdel|usermod|passwd|visudo|scp|rsync|patch)(?=\s|\$|[;&|\"'])" &&
    deny "commande de modification"
match '\bsed\s+(?:-\S+\s+)*(?:-[a-zA-Z]*i|--in-place)' && deny "sed -i"
match '\bcrontab\s+(?:-u\s+\S+\s+)?(?:-[er]|[^-\s])' && deny "modification de crontab"
match '\bdocker(?:-compose|\s+compose)?\s+(?:-{1,2}\S+(?:[ =](?!up|down|start|stop|restart|rm|kill|pull|build|run|create)[\w./~-]+)?\s+)*(?:up|down|start|stop|restart|rm|rmi|kill|pause|unpause|update|pull|push|build|create|run|rename|tag|commit|load|import|cp)\b' &&
    deny "commande docker qui modifie l'état"
match '\bdocker\s+(?:system|image|volume|network|container|builder|buildx|context|secret|config)\s+(?:prune|rm|remove|create|connect|disconnect|start|stop|restart|kill|build|pull|push|update)\b' &&
    deny "commande docker qui modifie l'état"
match '\bsystemctl\s+(?:-\S+\s+)*(?:start|stop|restart|reload\S*|try-\S+|enable|disable|mask|unmask|edit|daemon-re\S+|kill|set-\S+|isolate|reset-failed|reboot|poweroff|revert)\b' &&
    deny "changement d'état systemd"
match '\b(?:apt|apt-get|aptitude)\s+(?:-\S+\s+)*(?:install|remove|purge|autoremove|upgrade|full-upgrade|dist-upgrade|update|clean|autoclean)\b|\bdpkg\s+(?:-[irP]|--(?:install|remove|purge|configure))|\b(?:pacman|paru|yay)\s+(?:-[SRU](?!s\b|i\b|l\b|g\b|p\b)\S*|--(?:sync|remove|upgrade))|\bsnapper\s+(?:-\S+\s+(?:\S+\s+)?)*(?:create|delete|modify|undochange|rollback)' &&
    deny "gestion de paquets ou d'instantanés"
match '\bufw\s+(?:--\S+\s+)*(?:allow|deny|reject|limit|delete|insert|enable|disable|reload|reset|default|route)\b|\bip6?tables\s+(?:-t\s+\S+\s+)?-[ADIRFXPNZ]\b|\bnft\s+(?:add|insert|delete|flush|replace|create|-f)|\bfail2ban-client\s+(?:-\S+\s+)*(?:set|start|stop|reload|restart|unban|add)\b|\b(?:tailscale|wg-quick)\s+(?:up|down|set|logout|login)\b|\bwg\s+(?:set|setconf|addconf|syncconf)\b' &&
    deny "modification réseau ou pare-feu"
match '\bcurl\b[^|;&]*\s(?:-X\s*(?:POST|PUT|PATCH|DELETE)|--request[ =](?:POST|PUT|PATCH|DELETE)|-d\b|--data\S*|-F\b|--form\S*|-T\b|--upload-file)' &&
    deny "requête HTTP qui écrit"
match '(?i)\b(?:insert\s+into|update\s+\w+\s+set|delete\s+from|drop\s+(?:table|database|schema|index|role|user)|alter\s+(?:table|database|role|system)|truncate\s+table)\b' &&
    deny "requête SQL qui écrit"

# Redirections vers un fichier, sauf /dev/null, /tmp et les descripteurs (2>&1).
stripped=$(sed -E 's/[0-9]*&?>>?[[:space:]]*(\/dev\/(null|stderr|stdout)|\/tmp\/[^[:space:];|&"'"'"']*|&[0-9-])//g' <<<"$cmd")
grep -qP '(?:^|\s)(?:\d|&)?>>?\s*[~/.$a-zA-Z_]' <<<"$stripped" &&
    deny "écriture dans un fichier"

exit 0
