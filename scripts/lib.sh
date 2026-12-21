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

# Paquets Stow : dossiers de premier niveau contenant au moins une entrée cachée
# (.config, .local, .claude, .zshrc…). scripts/, packages/, system/ et tests/ n'en ont pas.
stow_packages() {
    local dir entries
    shopt -s nullglob
    for dir in "$ROOT"/*/; do
        entries=("$dir".[!.]*)
        ((${#entries[@]})) && basename "$dir"
    done
    shopt -u nullglob
}

stow_apply() {
    stow --dir="$ROOT" --target="$HOME" --simulate --restow "$@"
    stow --dir="$ROOT" --target="$HOME" --restow "$@"
}
