#!/usr/bin/env bash
# Initialise la session utilisateur : shells, liens Stow, DMS/Niri, intégrations et services.
# À lancer après install-system.sh, depuis une vraie session (D-Bus et systemd --user requis).
# Relançable : chaque étape vérifie ce qui est déjà en place.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
((EUID != 0)) || die "Lance ce script avec ton utilisateur normal, sans sudo."
load_profile
info "Profil : $PROFILE ($DESKTOP)"

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

clone_once() { # clone_once <url> <destination>
    if [[ -d $2 ]]; then
        ok "$(basename "$2") déjà présent"
    else
        git clone --depth=1 "$1" "$2"
    fi
}

section "Dossiers utilisateur"
mkdir -p "$HOME"/{.config,.local/bin,.cache/zsh,.local/state/zsh,.local/state/less,Projects}

section "Zsh : Oh My Zsh, fzf-tab, Powerlevel10k"
clone_once https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
clone_once https://github.com/Aloxaf/fzf-tab.git "$ZSH_CUSTOM/plugins/fzf-tab"
clone_once https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"

section "Liens Stow"
bash "$ROOT/scripts/stow-configs.sh"

section "Shell par défaut : Fish"
has fish || die "fish introuvable : relancer install-system.sh"
fish_bin="$(command -v fish)"
if [[ $(getent passwd "$USER" | cut -d: -f7) == "$fish_bin" ]]; then
    ok "déjà Fish"
else
    chsh -s "$fish_bin"
fi

section "Outils"
if has rustup && ! rustup show active-toolchain >/dev/null 2>&1; then
    rustup default stable
fi
has pkgfile && sudo pkgfile -u
has bat && bat cache --build >/dev/null && ok "cache bat"
has tldr && tldr --update && ok "pages tldr"

steps=(setup-nautilus setup-dev-tools setup-ides)
if [[ $DESKTOP == niri-dms ]]; then
    section "DMS / Niri"
    if has dms; then
        # La configuration Niri vient du dépôt : DMS ne doit compléter que ce qui manque.
        skip=()
        [[ -e $HOME/.config/niri/config.kdl ]] && skip=(--skip-existing)
        dms setup headless --compositor niri --terminal kitty "${skip[@]}"
    else
        warn "dms introuvable, étape ignorée"
    fi
    steps+=(setup-dms-plugins setup-command-center)
fi

for step in "${steps[@]}"; do
    section "${step#setup-}"
    bash "$ROOT/scripts/$step.sh"
done

section "Services utilisateur"
systemctl --user daemon-reload
if unit_exists --user niri.service && unit_exists --user dms.service; then
    systemctl --user add-wants niri.service dms.service
    ok "DMS démarre avec Niri"
fi
# Open WebUI (interface d'Ollama, http://127.0.0.1:8080) s'appuie sur uvx.
has uvx || warn "uv absent : open-webui.service échouera au démarrage"
enable_units --user pueued.service open-webui.service elephant.service syncthing.service

section "Docker"
if getent group docker >/dev/null; then
    if [[ " $(id -nG "$USER") " == *" docker "* ]]; then
        ok "déjà membre du groupe docker"
    else
        sudo usermod -aG docker "$USER"
        warn "groupe docker ajouté : effectif à la prochaine connexion (accès équivalent à root)"
    fi
fi

section "Validation"
if has zsh; then zsh -n "$HOME/.zshrc" && ok ".zshrc"; fi
if has fish; then fish --no-execute "$HOME/.config/fish/config.fish" && ok "config.fish"; fi
if [[ $DESKTOP == niri-dms ]] && has niri; then niri validate && ok "Niri"; fi
if [[ $DESKTOP == hyprland-* ]] && has Hyprland; then Hyprland --verify-config >/dev/null && ok "Hyprland"; fi

section "Terminé"
info "Déconnecte-toi puis reconnecte-toi pour appliquer le shell, les groupes et l'environnement."
if [[ $DESKTOP == niri-dms ]]; then
    info "Tester Niri depuis un TTY : niri-session -l"
    info "Puis l'écran de connexion : bash $ROOT/scripts/setup-greeter.sh"
fi
