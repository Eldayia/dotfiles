# Widgets de ligne de commande (liés dans keybindings.fish / tools.fish)

function __dotfiles_tv --description 'Insère le résultat de television (Alt+T)'
    set -l result (tv </dev/tty)
    if test $status -eq 0; and test -n "$result"
        commandline --insert -- (string escape -- $result)
    end
    commandline -f repaint
end

function favorites_menu --description 'Commandes favorites (Alt+G)'
    set -l file $__fish_config_dir/favorites.txt

    if not test -f "$file"
        echo "Aucun favori configuré."
        return 1
    end

    set -l selected (
        cat "$file" | fzf \
            --height=50% \
            --layout=reverse \
            --border \
            --prompt="★ Favoris > " \
            --header="Entrée : insérer | Échap : annuler"
    )

    if test -z "$selected"
        commandline -f repaint
        return
    end

    set -l fields (string split -m1 ' | ' -- "$selected")

    if test (count $fields) -ge 2
        commandline --replace -- "$fields[2]"
        commandline -f repaint
    end
end
