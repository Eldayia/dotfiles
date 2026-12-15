#!/usr/bin/env bash
# Lance DMS avec l'UI patchée "Favoris" si elle correspond à la version installée,
# sinon avec l'UI intégrée (le patch est alors reconstruit par ExecStartPost).
UI="$HOME/.local/share/dms-favorites/ui"
version="$(/usr/bin/dms version | awk '{print $NF}')"
if [[ -f "$UI/.favorites-patched" && "$(cat "$UI/VERSION" 2>/dev/null)" == "$version" ]]; then
    exec /usr/bin/dms run --session -c "$UI"
fi
exec /usr/bin/dms run --session
