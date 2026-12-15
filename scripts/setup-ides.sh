#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

install_from_list() {
    local list_file="$1"
    shift

    [[ -f "$list_file" ]] || return 0

    while IFS= read -r item; do
        [[ -n "$item" && "$item" != \#* ]] || continue
        "$@" "$item"
    done < "$list_file"
}

echo "======================================"
echo " IDE : extensions et plugins"
echo "======================================"

if command -v codium >/dev/null 2>&1; then
    install_from_list \
        "$ROOT/packages/vscodium-extensions.txt" \
        codium --install-extension
else
    echo "VSCodium absent (paquet AUR vscodium-bin), extensions ignorées."
fi

# Zed installe lui-même ses extensions (auto_install_extensions dans settings.json).
if command -v zeditor >/dev/null 2>&1 || command -v zed >/dev/null 2>&1; then
    echo "Zed : extensions installées au prochain lancement."
else
    echo "Zed absent (paquet zed), configuration seulement liée."
fi

if command -v clion >/dev/null 2>&1; then
    install_from_list \
        "$ROOT/packages/clion-plugins.txt" \
        clion installPlugins
else
    echo "CLion absent, plugins ignorés."
fi

echo
echo "Réglages suivis :"
echo "  - VSCodium: préférences, raccourcis Vim/which-key, tâches 42, extensions Open VSX"
echo "  - Zed     : préférences, raccourcis Vim, tâches 42, débogage LLDB"
echo "  - CLion   : thème et style de code C++"
echo
echo "Les comptes, licences, projets récents, caches et index restent locaux."
