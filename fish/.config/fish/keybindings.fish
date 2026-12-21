bind up history-search-backward
bind down history-search-forward
bind ctrl-left backward-word
bind ctrl-right forward-word
bind home beginning-of-line
bind end end-of-line
bind delete delete-char
bind ctrl-a beginning-of-line
bind ctrl-e end-of-line
bind ctrl-u backward-kill-line
bind ctrl-k kill-line
bind ctrl-w backward-kill-word
bind ctrl-p up-line
bind ctrl-n down-line
bind ctrl-space accept-autosuggestion

# Widgets
bind \eg favorites_menu # Alt+G : commandes favorites (favorites.txt)
bind alt-u 'commandline -a " &| haste"; commandline -f execute' # Alt+U : envoie la sortie sur haste

# Complétion (functions.d/completion.fish)
bind tab __fzf_complete # Tab : menu fzf avec aperçu (Maj+Tab : menu natif)
bind f1 __tldr_current # F1 : tldr de la commande en cours (Alt+H : manuel, Alt+W : résumé)

# Atuin : Ctrl+R historique, Alt+F reprise des conversations IA
# (Ctrl+T reste au sélecteur de fichiers de fzf, cf. bind_ai_resume dans atuin/config.toml)
bind alt-f _atuin_ai_resume
