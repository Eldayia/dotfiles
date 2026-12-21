# === Coach 42 — suivi automatique du shell (fish) ===
# À ajouter à la FIN de ton ~/.config/fish/config.fish
# - enregistre tes dernières commandes (contexte pour le coach)
# - capture automatiquement tes builds/tests, même si tu oublies le mot "coach"

mkdir -p ~/.cache/coachd

function coach_preexec --on-event preexec
    set -g COACH_LAST_CMD $argv[1]
end

function coach_postexec --on-event fish_postexec
    set -l ec $status
    if set -q COACH_LAST_CMD; and test -n "$COACH_LAST_CMD"
        ~/.local/bin/coach hook "$COACH_LAST_CMD" "$ec" >/dev/null 2>&1 &
    end
    set -e COACH_LAST_CMD
end

# capture automatique des commandes de build/test (sortie complète → coach)
for c in make gcc cc clang g++ cmake norminette valgrind pytest cargo go npm
    alias $c "coach run $c"
end

function coachd-watch --description 'Démarre la surveillance des fichiers'
    if not pgrep -f "coachd watch" >/dev/null
        nohup python3 ~/.local/bin/coachd watch $HOME/42 >/dev/null 2>&1 &
    end
end
