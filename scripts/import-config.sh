#!/usr/bin/env bash
# Importe une configuration existante de $HOME dans un paquet Stow, puis la relie.
# Usage : import-config.sh <paquet> <chemin>…
#   import-config.sh hyprland ~/.config/hypr
#   import-config.sh noctalia ~/.config/noctalia
# Le dossier ou fichier est déplacé dans <paquet>/<même chemin relatif à $HOME>,
# puis Stow crée le lien à sa place. Rien n'est écrasé : une destination déjà
# présente dans le dépôt arrête le script.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
(($# >= 2)) || die "Usage : $(basename "$0") <paquet> <chemin>…"
package=$1
shift
[[ $package =~ ^[a-z0-9][a-z0-9._-]*$ ]] || die "Nom de paquet invalide : $package"

for path in "$@"; do
    source_path="$(realpath -s -- "$path")"
    [[ $source_path == "$HOME"/* ]] || die "$path n'est pas dans $HOME"
    [[ -e $source_path ]] || die "$path n'existe pas"
    [[ -L $source_path ]] && die "$path est déjà un lien (déjà géré ?)"
    destination="$ROOT/$package/${source_path#"$HOME"/}"
    [[ -e $destination ]] && die "Existe déjà dans le dépôt : ${destination#"$ROOT"/}"
done

for path in "$@"; do
    source_path="$(realpath -s -- "$path")"
    destination="$ROOT/$package/${source_path#"$HOME"/}"
    mkdir -p "$(dirname "$destination")"
    mv -- "$source_path" "$destination"
    ok "${source_path/#$HOME/\~} → ${destination#"$ROOT"/}"
done

stow_apply "$package"
ok "$package relié"

load_profile
mapfile -t reserved < <(profile_get "$PROFILE" STOW)
if [[ " ${reserved[*]} " != *" $package "* ]]; then
    info "$package est maintenant commun à toutes les machines. S'il est propre à celle-ci,"
    info "ajoute-le à STOW dans hosts/$PROFILE.conf."
fi
info "Vérifie le contenu (secrets, caches) avec git status avant de commiter."
