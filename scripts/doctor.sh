#!/usr/bin/env bash
# Bilan de santé des dotfiles, sans rien modifier :
#   - liens Stow (conflits, liens cassés vers le dépôt)
#   - fichiers non suivis ou ignorés par erreur dans les paquets
#   - écart entre packages/*.txt et les paquets installés
#   - dossiers de ~/.config non gérés (pour repérer une config à ajouter)
# Usage : doctor.sh
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$ROOT"
load_profile
info "Profil : $PROFILE ($DESKTOP)"
issues=0
# Comme read_list, mais garde les espaces internes (« Proton Pass »).
read_list_raw() { [[ -f $1 ]] && sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d' "$1"; }
flag() {
    warn "$@"
    issues=$((issues + 1))
}

section "Stow"
if bash scripts/stow-configs.sh --check >/dev/null 2>&1; then
    ok "tous les paquets se déploient sans conflit"
else
    flag "conflit : lancer bash scripts/stow-configs.sh --check pour le détail"
fi
mapfile -t broken < <(find "$HOME" -maxdepth 5 \( -path "$ROOT" -o -path "$HOME/.cache" -o -path "$HOME/.local/share" \) -prune \
    -o -xtype l -lname "*${ROOT##*/}/*" -print 2>/dev/null)
for link in "${broken[@]}"; do flag "lien cassé : ${link/#$HOME/\~}"; done
((${#broken[@]})) || ok "aucun lien cassé vers le dépôt"

section "Dépôt"
mapfile -t untracked < <(git ls-files --others --exclude-standard)
for file in "${untracked[@]}"; do flag "non suivi : $file"; done
((${#untracked[@]})) || ok "aucun fichier non suivi"

section "Paquets"
if has pacman; then
    listed="$(cat <(package_list pacman) <(package_list aur) | sort -u)"
    # Paquets -debug : sous-produits de compilation, jamais à réinstaller.
    mapfile -t unlisted < <(comm -23 <(pacman -Qqe | grep -v -- '-debug$' | sort) <(echo "$listed"))
    mapfile -t uninstalled < <(comm -13 <(pacman -Qq | sort) <(echo "$listed"))
    mapfile -t misplaced < <(comm -12 <(package_list aur) <(pacman -Qqn | sort))
    ((${#unlisted[@]})) && flag "installés mais absents des listes : ${unlisted[*]}"
    ((${#uninstalled[@]})) && flag "listés mais pas installés : ${uninstalled[*]}"
    ((${#misplaced[@]})) && flag "dans aur.txt mais venant des dépôts officiels : ${misplaced[*]}"
    ((${#unlisted[@]} + ${#uninstalled[@]} + ${#misplaced[@]})) || ok "listes à jour"
fi

section "Dossiers de .config non gérés"
# packages/unmanaged.txt liste l'état d'applications volontairement hors du dépôt
# (comptes, caches, profils de navigateur…) : seuls les nouveaux venus sont signalés.
known="$ROOT/packages/unmanaged.txt"
# Les paquets du SKIP_STOW de la machine sont gérés localement exprès.
load_profile
skipped=()
for package in "${PROFILE_SKIP_STOW[@]}"; do
    for entry in "$ROOT/$package"/.config/*; do
        [[ -e $entry ]] && skipped+=("${entry##*/}")
    done
done
mapfile -t unmanaged < <(
    find "$HOME/.config" -mindepth 1 -maxdepth 1 -print0 2>/dev/null |
        while IFS= read -r -d '' entry; do
            [[ $(readlink -f "$entry") == "$ROOT"/* ]] && continue
            [[ -d $entry ]] && [[ -n $(find "$entry" -maxdepth 4 -type l -lname "*${ROOT##*/}/*" -print -quit 2>/dev/null) ]] && continue
            printf '%s\n' "${entry##*/}"
        done | sort | comm -23 - <({
            read_list_raw "$known"
            printf '%s\n' "${skipped[@]}"
        } | sort)
)
if ((${#unmanaged[@]})); then
    info "Nouveaux dans ~/.config : à versionner (nouveau paquet Stow) ou à ajouter à packages/unmanaged.txt"
    printf '      %s\n' "${unmanaged[@]}"
else
    ok "rien de nouveau"
fi

section "Bilan"
if ((issues)); then warn "$issues point(s) à corriger"; else ok "tout est en ordre"; fi
exit $((issues > 0))
