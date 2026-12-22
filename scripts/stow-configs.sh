#!/usr/bin/env bash
# Déploie tous les paquets Stow du dépôt dans $HOME.
# Usage : stow-configs.sh [--check] [paquet…]
#   --check  simulation seule (aucun lien modifié), utile avant un pull ou après un ajout
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
has stow || die "stow introuvable : sudo pacman -S stow"
load_profile

check=0
[[ ${1-} == --check ]] && check=1 && shift

if (($#)); then
    packages=("$@")
else
    mapfile -t packages < <(stow_packages)
fi
((${#packages[@]})) || die "Aucun paquet Stow trouvé dans $ROOT"

# Dossiers remplis par les applications (caches, extensions, état) : ils doivent
# exister avant Stow, sinon le dossier entier deviendrait un lien vers le dépôt.
mkdir -p "$HOME/.claude" "$HOME/.config/zed" "$HOME/.config/VSCodium/User" "$HOME/.config/systemd/user" "$HOME/.local/bin"

# Paquets liés fichier par fichier : leurs dossiers reçoivent aussi des fichiers locaux.
no_folding=(nautilus)
folded=() unfolded=()
for package in "${packages[@]}"; do
    [[ -d $ROOT/$package ]] || die "Paquet inconnu : $package"
    if [[ " ${no_folding[*]} " == *" $package "* ]]; then unfolded+=("$package"); else folded+=("$package"); fi
done

run_stow() {
    if ((${#folded[@]})); then
        stow --dir="$ROOT" --target="$HOME" "$@" --restow "${folded[@]}" || return 1
    fi
    if ((${#unfolded[@]})); then
        stow --dir="$ROOT" --target="$HOME" --no-folding "$@" --restow "${unfolded[@]}" || return 1
    fi
}

section "Simulation (${#packages[@]} paquets, profil $PROFILE)"
run_stow --simulate || die "Conflit Stow : voir « Résoudre un conflit » dans le README, puis relancer."
ok "aucun conflit"
((check)) && exit 0

section "Déploiement"
run_stow
ok "${packages[*]}"
