#!/usr/bin/env bash
# Installe le setup dans ~/.config/opencode
#   --link  (defaut) : liens symboliques vers ce dossier (pratique avec des dotfiles)
#   --copy           : copie les fichiers
#   --dry-run        : affiche ce qui serait fait, sans rien toucher
# Les fichiers existants sont sauvegardes dans ~/.config/opencode/backup-<date>/
# L'authentification (~/.local/share/opencode) n'est jamais touchee.
set -euo pipefail

MODE="link"
DRY=0
for arg in "$@"; do
  case "$arg" in
    --link) MODE="link" ;;
    --copy) MODE="copy" ;;
    --dry-run) DRY=1 ;;
    -h|--help)
      sed -n '2,7p' "$0"
      exit 0
      ;;
    *) echo "Option inconnue : $arg" >&2; exit 1 ;;
  esac
done

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$DEST/backup-$STAMP"
ITEMS=(opencode.jsonc AGENTS.md agents commands prompts)

run() {
  if [ "$DRY" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

backup() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    run mkdir -p "$BACKUP"
    run mv "$target" "$BACKUP/"
    echo "sauvegarde : $target -> $BACKUP/"
  fi
}

run mkdir -p "$DEST"

# Un opencode.json (sans c) a cote du .jsonc creerait deux configs concurrentes
if [ -e "$DEST/opencode.json" ]; then
  echo "ATTENTION : $DEST/opencode.json existe, il est mis de cote pour eviter un conflit."
  backup "$DEST/opencode.json"
fi

for item in "${ITEMS[@]}"; do
  backup "$DEST/$item"
  if [ "$MODE" = "link" ]; then
    run ln -s "$SRC/$item" "$DEST/$item"
  else
    run cp -r "$SRC/$item" "$DEST/$item"
  fi
  echo "$MODE : $DEST/$item"
done

echo
echo "Installe dans $DEST (mode $MODE)."
echo "Etape suivante : bash $SRC/scripts/check-models.sh"
