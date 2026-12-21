# ============================================================
# KEYBINDINGS
# ============================================================

bindkey -e


# ============================================================
# HISTORY SUBSTRING SEARCH
# ============================================================

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down


# ============================================================
# NAVIGATION
# ============================================================

bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word


# Home
bindkey '^[[H' beginning-of-line
bindkey '^[[1~' beginning-of-line


# End
bindkey '^[[F' end-of-line
bindkey '^[[4~' end-of-line


# Delete
bindkey '^[[3~' delete-char


# ============================================================
# EMACS SHORTCUTS
# ============================================================

bindkey '^A' beginning-of-line

bindkey '^E' end-of-line

bindkey '^U' backward-kill-line

bindkey '^K' kill-line

bindkey '^W' backward-kill-word

bindkey '^P' up-history

bindkey '^N' down-history


# ============================================================
# AUTOSUGGESTIONS
# ============================================================

bindkey '^ ' autosuggest-accept


# ============================================================
# WIDGETS (functions.d/widgets.zsh)
# ============================================================

bindkey '^[g' _favorites_menu
bindkey '^[u' _haste_execute

# F1 : tldr de la commande en cours (Alt+H : manuel, via run-help)
bindkey '^[OP' _tldr_current
bindkey '^[[11~' _tldr_current


# ============================================================
# ATUIN
#
# Ctrl+R historique, Alt+F reprise des conversations IA.
# Ctrl+T reste au sélecteur de fichiers de fzf
# (bind_ai_resume = false dans atuin/config.toml).
# ============================================================

bindkey '^[f' atuin-ai-resume
