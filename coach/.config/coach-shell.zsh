# === Coach 42 — suivi automatique du shell (zsh) ===
# À ajouter à la FIN de ton ~/.zshrc
# - enregistre tes dernières commandes (contexte pour le coach)
# - capture automatiquement tes builds/tests, même si tu oublies le mot "coach"

mkdir -p ~/.cache/coachd

autoload -Uz add-zsh-hook

coach_preexec() { COACH_LAST_CMD="$1"; }

coach_precmd() {
  local ec=$?
  if [ -n "$COACH_LAST_CMD" ]; then
    ~/.local/bin/coach hook "$COACH_LAST_CMD" "$ec" >/dev/null 2>&1 &!
  fi
  COACH_LAST_CMD=""
}

add-zsh-hook preexec coach_preexec
add-zsh-hook precmd coach_precmd

# capture automatique des commandes de build/test (sortie complète → coach)
for c in make gcc cc clang g++ cmake norminette valgrind pytest cargo go npm; do
  alias "$c=coach run $c"
done
alias coachd-watch='pgrep -f "coachd watch" >/dev/null || (nohup python3 ~/.local/bin/coachd watch $HOME/42 >/dev/null 2>&1 &)'
