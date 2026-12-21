#!/usr/bin/env bash
# Construit une copie de l'UI intégrée de dux-shell avec le patch "Favoris" du lanceur
# (les apps épinglées apparaissent dans la section Favoris).
# Usage : dms-favorites-ui.sh [--if-outdated]   puis : systemctl --user restart dms
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH="$ROOT/dms/patches/dux-launcher-favorites.patch"
BASE="$HOME/.local/share/dms-favorites"
TARGET="$BASE/ui"
version="$(/usr/bin/dms version | awk '{print $NF}')"

if [[ "${1:-}" == "--if-outdated" && -f "$TARGET/.favorites-patched" && "$(cat "$TARGET/VERSION")" == "$version" ]]; then
    exit 0
fi

# L'UI intégrée est extraite par "dms run" dans /run/user/UID/dms-shell/<hash>.
src=""
shopt -s nullglob
for d in /run/user/"$(id -u)"/dms-shell/*/; do
    [[ -f "$d/shell.qml" && "$(cat "$d/VERSION" 2>/dev/null)" == "$version" ]] || continue
    [[ -z $src || $d -nt $src ]] && src="$d" # le plus récent
done
shopt -u nullglob
if [[ -z "$src" ]]; then
    echo "UI $version introuvable dans /run : DMS doit avoir tourné une fois avec l'UI intégrée." >&2
    exit 1
fi

mkdir -p "$BASE"
staged="$BASE/ui.next"
rm -rf "$staged"
cp -R -- "$src" "$staged"
chmod -R u+w "$staged"
if ! patch --batch --fuzz=0 -p1 -d "$staged" -i "$PATCH" >/dev/null; then
    rm -rf "$staged"
    echo "Le patch Favoris ne s'applique plus sur dux-shell $version : il faut le mettre à jour." >&2
    /usr/bin/dms notify "DMS Favoris" "Patch à mettre à jour pour $version (UI d'origine utilisée)" >/dev/null 2>&1 || true
    exit 1
fi
touch "$staged/.favorites-patched"
rm -rf "$BASE/ui.previous"
[[ -d "$TARGET" ]] && mv "$TARGET" "$BASE/ui.previous"
mv "$staged" "$TARGET"
echo "UI Favoris prête pour dux-shell $version : $TARGET"
