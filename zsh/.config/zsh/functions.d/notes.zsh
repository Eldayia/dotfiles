# Obsidian (vault/Public) → site Quartz
typeset -g NOTES_ROOT="$HOME/Workspace/42/notes"

# Copie les notes publiques du vault vers Quartz
qsync() {
    rsync -av --delete \
        --exclude='.obsidian/' \
        --exclude='.trash/' \
        "$NOTES_ROOT/vault/Public" \
        "$NOTES_ROOT/42-notes/content/"
}

# qsync puis serveur Quartz local
qserve() {
    qsync || return 1
    cd "$NOTES_ROOT/42-notes" || return 1
    npx quartz build --serve
}

# qsync puis publication Quartz
qdeploy() {
    qsync || return 1
    cd "$NOTES_ROOT/42-notes" || return 1
    npx quartz sync
}
