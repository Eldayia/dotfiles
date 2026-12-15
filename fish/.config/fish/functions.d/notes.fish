# Obsidian (vault/Public) → site Quartz
set -g __notes_root $HOME/Workspace/42/notes

function qsync --description 'Copie les notes publiques du vault vers Quartz'
    rsync -av --delete --exclude='.obsidian/' --exclude='.trash/' \
        $__notes_root/vault/Public \
        $__notes_root/42-notes/content/
end

function qserve --description 'qsync puis serveur Quartz local'
    qsync; or return
    cd $__notes_root/42-notes; and npx quartz build --serve
end

function qdeploy --description 'qsync puis publication Quartz'
    qsync; or return
    cd $__notes_root/42-notes; and npx quartz sync
end
