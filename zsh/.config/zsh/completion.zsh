# ============================================================
# ZSH COMPLETION
# ============================================================

zstyle ':completion:*' menu select


# ------------------------------------------------------------
# Completers
# ------------------------------------------------------------

zstyle ':completion:*' completer \
    _extensions \
    _complete \


# ------------------------------------------------------------
# Case-insensitive matching
# ------------------------------------------------------------

zstyle ':completion:*' matcher-list \
    '' \
    'm:{a-zA-Z}={A-Za-z}' \
    'r:|[._-]=* r:|=*'


# ------------------------------------------------------------
# Formatting
# ------------------------------------------------------------

zstyle ':completion:*' group-name ''

zstyle ':completion:*:descriptions' format '[%d]'

zstyle ':completion:*:messages' format '%d'

zstyle ':completion:*:warnings' format 'No matches found'

# ------------------------------------------------------------
# Colors
# ------------------------------------------------------------

zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"


# ------------------------------------------------------------
# Completion cache
# ------------------------------------------------------------

zstyle ':completion:*' use-cache on

zstyle ':completion:*' cache-path \
    "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completion"


# ------------------------------------------------------------
# Filesystem
# ------------------------------------------------------------

# Include dotfiles and hidden directories in TAB/fzf-tab results.
zstyle ':completion:*' glob-dots true

zstyle ':completion:*' special-dirs true
zstyle ':completion:*' squeeze-slashes true


# ------------------------------------------------------------
# Processes
# ------------------------------------------------------------

zstyle ':completion:*:*:kill:*:processes' command \
    'ps -u $USER -o pid,user,comm -w -w'

# ============================================================
# FZF-TAB
# ============================================================

zstyle ':fzf-tab:*' fzf-command fzf

zstyle ':fzf-tab:*' switch-group '<' '>'

# Thème et raccourcis communs : ~/.config/fzf/fzfrc (FZF_DEFAULT_OPTS_FILE)
zstyle ':fzf-tab:*' use-fzf-default-opts yes


# ------------------------------------------------------------
# Groups
# ------------------------------------------------------------

# Catppuccin Mocha : yellow, blue, mauve, teal, green
zstyle ':fzf-tab:*' group-colors \
    $'\033[1;38;2;249;226;175m' \
    $'\033[1;38;2;137;180;250m' \
    $'\033[1;38;2;203;166;247m' \
    $'\033[1;38;2;148;226;213m' \
    $'\033[1;38;2;166;227;161m'


# ------------------------------------------------------------
# Generic previews (complete-preview, partagé avec fish)
#
# Option → manuel, commande → tldr, fichier/image/PDF/archive…, branche git,
# processus, service, paquet, hôte ssh. Voir ~/.local/bin/complete-preview.
# ------------------------------------------------------------

zstyle ':fzf-tab:complete:*:*' fzf-preview \
    'local -a extra
     [[ -n "$realpath" ]] && extra=(--path "$realpath")
     complete-preview "${extra[@]}" "$word" "${(@)words[1,-2]}"'
