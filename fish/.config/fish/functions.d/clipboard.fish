function copyfile --description 'Copie le contenu d’un fichier dans le presse-papiers'
    test (count $argv) -eq 1; or return 1
    fish_clipboard_copy <$argv[1]
end

function copypath --description 'Copie le dossier courant dans le presse-papiers'
    pwd | fish_clipboard_copy
end

function copybuffer --description 'Copie la ligne de commande dans le presse-papiers'
    commandline | fish_clipboard_copy
end
