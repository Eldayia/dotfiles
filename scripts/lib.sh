# shellcheck shell=bash
# Fonctions communes aux scripts du dépôt : `source "$(dirname "$0")/lib.sh"`.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export ROOT

if [[ -t 1 ]]; then
    _bold=$'\e[1m' _blue=$'\e[34m' _yellow=$'\e[33m' _red=$'\e[31m' _green=$'\e[32m' _reset=$'\e[0m'
else
    _bold='' _blue='' _yellow='' _red='' _green='' _reset=''
fi

section() { printf '\n%s%s==> %s%s\n' "$_bold" "$_blue" "$1" "$_reset"; }
info() { printf '    %s\n' "$*"; }
ok() { printf '    %s✓%s %s\n' "$_green" "$_reset" "$*"; }
warn() { printf '    %s!%s %s\n' "$_yellow" "$_reset" "$*" >&2; }
die() {
    printf '%s✗ %s%s\n' "$_red" "$*" "$_reset" >&2
    exit 1
}
has() { command -v "$1" >/dev/null 2>&1; }

# Lit une liste de paquets/extensions : une entrée par ligne, # pour les commentaires.
read_list() {
    sed -e 's/#.*//' -e 's/[[:space:]]//g' "$1" | grep -v '^$' || true
}

# Le service ou timer est-il fourni par un paquet installé ?
unit_exists() {
    local scope=()
    [[ ${1-} == --user ]] && scope=(--user) && shift
    [[ -n $(systemctl "${scope[@]}" list-unit-files --no-legend "$1" 2>/dev/null) ]]
}

# Active (et démarre) les unités existantes, signale les autres sans échouer.
enable_units() {
    local scope=() sudo=(sudo) now=(--now) unit
    if [[ ${1-} == --user ]]; then
        scope=(--user) sudo=()
        shift
    fi
    if [[ ${1-} == --no-now ]]; then
        now=()
        shift
    fi
    for unit in "$@"; do
        if unit_exists "${scope[@]}" "$unit"; then
            "${sudo[@]}" systemctl "${scope[@]}" enable "${now[@]}" "$unit" && ok "$unit"
        else
            warn "$unit absent, ignoré"
        fi
    done
}

# ---------------------------------------------------------------- profils machine
# hosts/<profil>.conf décrit une machine (HOSTNAMES, DESKTOP, STOW, SKIP_STOW,
# SYSTEM_FILES, SERVICES). Le profil est DOTFILES_HOST, sinon celui dont
# HOSTNAMES contient `hostnamectl hostname`.

# Lit une variable d'un profil sans polluer le shell courant : profile_get <profil> <VAR>
profile_get() {
    (
        # shellcheck source=/dev/null
        source "$ROOT/hosts/$1.conf"
        declare -n value="$2"
        printf '%s\n' "${value[@]}"
    )
}

profiles() {
    local file
    for file in "$ROOT"/hosts/*.conf; do
        [[ -e $file ]] && basename "$file" .conf
    done
}

detect_profile() {
    local host profile
    if [[ -n ${DOTFILES_HOST-} ]]; then
        [[ -f $ROOT/hosts/$DOTFILES_HOST.conf ]] || die "Profil inconnu : DOTFILES_HOST=$DOTFILES_HOST"
        echo "$DOTFILES_HOST"
        return
    fi
    host="$(hostnamectl hostname 2>/dev/null || cat /etc/hostname)"
    for profile in $(profiles); do
        if profile_get "$profile" HOSTNAMES | grep -qx -- "$host"; then
            echo "$profile"
            return
        fi
    done
    die "Aucun profil pour la machine « $host » : ajoute-la à HOSTNAMES dans hosts/*.conf, ou lance avec DOTFILES_HOST=<$(profiles | paste -sd'|')>."
}

# Charge le profil courant dans PROFILE, DESKTOP, PROFILE_STOW, PROFILE_SKIP_STOW,
# SYSTEM_FILES, SERVICES.
# shellcheck disable=SC2034 # variables lues par les scripts qui sourcent lib.sh
load_profile() {
    [[ -n ${PROFILE-} ]] && return
    PROFILE="$(detect_profile)" || exit 1
    DESKTOP="$(profile_get "$PROFILE" DESKTOP)"
    mapfile -t PROFILE_STOW < <(profile_get "$PROFILE" STOW)
    mapfile -t PROFILE_SKIP_STOW < <(profile_get "$PROFILE" SKIP_STOW)
    mapfile -t SYSTEM_FILES < <(profile_get "$PROFILE" SYSTEM_FILES)
    mapfile -t SERVICES < <(profile_get "$PROFILE" SERVICES)
    export PROFILE
}

# Listes de paquets du profil : package_list pacman|aur (commune + machine).
package_list() {
    load_profile
    local file
    for file in "$ROOT/packages/common/$1.txt" "$ROOT/packages/$PROFILE/$1.txt"; do
        [[ -f $file ]] && read_list "$file"
    done | sort -u
}

# Tous les dossiers Stow : premier niveau, avec au moins une entrée cachée
# (.config, .local, .claude, .zshrc…). scripts/, packages/, hosts/, system/ et tests/ n'en ont pas.
all_stow_packages() {
    local dir entries
    shopt -s nullglob
    for dir in "$ROOT"/*/; do
        entries=("$dir".[!.]*)
        ((${#entries[@]})) && basename "$dir"
    done
    shopt -u nullglob
}

# Paquets Stow de cette machine : les communs (cités dans aucun profil), sauf ceux
# de son SKIP_STOW, + les siens.
stow_packages() {
    load_profile
    local profile reserved=()
    for profile in $(profiles); do
        mapfile -t -O "${#reserved[@]}" reserved < <(profile_get "$profile" STOW)
    done
    {
        all_stow_packages | grep -vxF -f <(printf '%s\n' "${reserved[@]}" "${PROFILE_SKIP_STOW[@]}" '')
        for profile in "${PROFILE_STOW[@]}"; do
            if [[ -d $ROOT/$profile ]]; then echo "$profile"; else warn "paquet Stow $profile absent du dépôt, ignoré"; fi
        done
    } | sort -u
}

stow_apply() {
    stow --dir="$ROOT" --target="$HOME" --simulate --restow "$@"
    stow --dir="$ROOT" --target="$HOME" --restow "$@"
}
