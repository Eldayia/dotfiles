#!/usr/bin/env bash
# Installe les paquets (pacman.txt, aur.txt) et configure les services système.
# Relançable : --needed ignore ce qui est déjà à jour.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

[[ -f /etc/arch-release ]] || die "Ce script est prévu pour Arch Linux."
((EUID != 0)) || die "Lance ce script avec ton utilisateur normal, sans sudo."

section "Mise à jour du système"
sudo pacman -Syu

section "Paquets officiels (packages/pacman.txt)"
# DMS (dux-shell) est installé plus bas, après son fournisseur niri-spicy-git.
mapfile -t official < <(read_list "$ROOT/packages/pacman.txt" | grep -vx 'dux-shell')
missing=()
for package in "${official[@]}"; do
    pacman -Si "$package" >/dev/null 2>&1 || pacman -Sg "$package" >/dev/null 2>&1 || missing+=("$package")
done
if ((${#missing[@]})); then
    warn "Introuvables dans les dépôts configurés (multilib ? dépôt tiers ?), ignorés : ${missing[*]}"
    mapfile -t official < <(printf '%s\n' "${official[@]}" | grep -vxF -f <(printf '%s\n' "${missing[@]}"))
fi
sudo pacman -S --needed "${official[@]}"

section "paru"
if has paru; then
    ok "déjà installé"
else
    build_dir="$(mktemp -d)"
    trap 'rm -rf "$build_dir"' EXIT
    git clone --depth=1 https://aur.archlinux.org/paru.git "$build_dir/paru"
    (cd "$build_dir/paru" && makepkg -si)
fi

section "Niri-Spicy puis DMS"
paru -S --needed niri-spicy-git
# Sans ce garde-fou, pacman remplacerait Niri-Spicy par Niri vanilla en installant DMS.
pacman -T niri >/dev/null 2>&1 ||
    die "niri-spicy-git ne fournit pas la dépendance 'niri' : installation de dux-shell annulée."
ok "niri-spicy-git fournit niri"
sudo pacman -S --needed dux-shell

section "Paquets AUR (packages/aur.txt)"
mapfile -t aur < <(read_list "$ROOT/packages/aur.txt")
# Un seul nom inconnu ferait échouer toute la transaction : on l'écarte avec un avertissement.
mapfile -t available < <(paru -Si "${aur[@]}" 2>/dev/null | awk -F' *: ' '$1 == "Name" {print $2}')
mapfile -t unknown < <(comm -23 <(printf '%s\n' "${aur[@]}" | sort -u) <(printf '%s\n' "${available[@]}" | sort -u))
((${#unknown[@]})) && warn "Absents de l'AUR, ignorés : ${unknown[*]}"
((${#available[@]})) && paru -S --needed "${available[@]}"

section "Services système"
enable_units NetworkManager.service bluetooth.service power-profiles-daemon.service \
    smartd.service ollama.service keyd.service
enable_units --no-now fstrim.timer

section "Fichiers système (system/etc)"
# keyd : appui court sur Super gauche = F24 (Command Center), appui long = Super.
sudo install -Dm644 "$ROOT/system/etc/keyd/command-center.conf" /etc/keyd/command-center.conf
has keyd && sudo keyd reload
# Le lecteur d'empreintes ELAN décroche parfois de l'USB au premier login sinon.
sudo install -Dm644 "$ROOT/system/etc/udev/rules.d/90-elan-fprint-nosuspend.rules" \
    /etc/udev/rules.d/90-elan-fprint-nosuspend.rules
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=usb --action=add
ok "keyd et udev"

section "Dossiers utilisateur"
xdg-user-dirs-update

section "Terminé"
info "Niri : $(niri --version 2>/dev/null || echo '?')"
info "DMS  : $(dms version 2>/dev/null || echo '?')"
info "Étape suivante : bash $ROOT/scripts/stow-configs.sh"
