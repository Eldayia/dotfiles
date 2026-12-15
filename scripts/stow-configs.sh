#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
shopt -s nullglob
packages=()
for directory in "$ROOT"/*/; do
    # Un paquet Stow est un dossier qui contient au moins une entrée cachée (.config, .local, .claude, .zshrc...).
    dotentries=("$directory".[!.]*)
    ((${#dotentries[@]})) || continue
    packages+=("$(basename "$directory")")
done
# Dossiers remplis par les applications (caches, extensions, état) : ils doivent
# exister avant Stow, sinon le dossier entier deviendrait un lien vers le dépôt.
mkdir -p "$HOME/.config/zed" "$HOME/.config/VSCodium/User"
if ((${#packages[@]})); then
    stow --dir="$ROOT" --target="$HOME" --simulate --restow "${packages[@]}"
    stow --dir="$ROOT" --target="$HOME" --restow "${packages[@]}"
fi
