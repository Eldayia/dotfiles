function __42ex_index_values --argument-names field
    set -l index $XDG_CACHE_HOME/42ex/index-v2.json
    test -r $index; and command -q jq; or return
    switch $field
        case name id
            jq -r --arg field $field '.rows[] | [.[$field], (.name + " · " + (.levels | join(", ")))] | @tsv' $index 2>/dev/null
        case levels repos
            jq -r --arg field $field '[.rows[] | .[$field][]] | unique[]' $index 2>/dev/null
    end
end

complete -c 42ex -f
complete -c 42ex -n __fish_use_subcommand -a browse -d 'Ouvrir la bibliothèque interactive'
complete -c 42ex -n __fish_use_subcommand -a list -d 'Lister les exercices'
complete -c 42ex -n __fish_use_subcommand -a index -d 'Lister les exercices'
complete -c 42ex -n __fish_use_subcommand -a random -d 'Choisir un exercice au hasard'
complete -c 42ex -n __fish_use_subcommand -a work -d 'Créer un dossier de travail'
complete -c 42ex -n __fish_use_subcommand -a solution -d 'Afficher les corrections'
complete -c 42ex -n __fish_use_subcommand -a show -d 'Afficher le sujet'
complete -c 42ex -n __fish_use_subcommand -a files -d 'Afficher les fichiers associés'
complete -c 42ex -n __fish_use_subcommand -a stats -d 'Afficher les statistiques'
complete -c 42ex -n __fish_use_subcommand -a doctor -d 'Vérifier les sources'
complete -c 42ex -n __fish_use_subcommand -a refresh -d "Reconstruire l'index"
complete -c 42ex -n __fish_use_subcommand -a init -d 'Initialiser la configuration'
complete -c 42ex -n __fish_use_subcommand -a add -d 'Ajouter un dépôt source'
complete -c 42ex -n __fish_use_subcommand -a 'sources repos' -d 'Lister les dépôts sources'
complete -c 42ex -n __fish_use_subcommand -a help -d "Afficher l'aide"
complete -c 42ex -n '__fish_use_subcommand; or __fish_seen_subcommand_from show solution work files' -a '(__42ex_index_values name)'
complete -c 42ex -n '__fish_seen_subcommand_from add' -a '(__fish_complete_directories)'

complete -c 42ex -s h -l help -d "Afficher l'aide"
complete -c 42ex -l config -rF -d 'Fichier des chemins sources'
complete -c 42ex -l level -l niveau -x -a '(__42ex_index_values levels)' -d 'Filtrer par niveau, module ou examen'
complete -c 42ex -l repo -x -a '(__42ex_index_values repos)' -d 'Filtrer par dépôt'
complete -c 42ex -l id -x -a '(__42ex_index_values id)' -d "Identifiant de l'exercice"
complete -c 42ex -l with-subject -d 'Exiger un énoncé'
complete -c 42ex -l with-solution -d 'Exiger une correction'
complete -c 42ex -l refresh -d "Reconstruire l'index"
complete -c 42ex -l work -d 'Créer aussi un dossier de travail'
complete -c 42ex -l workdir -r -a '(__fish_complete_directories)' -d 'Racine des dossiers de travail'
complete -c 42ex -l temp -d 'Créer un dossier de travail temporaire'
