# Tab : complétions de fish dans un menu fzf, avec aperçu (complete-preview).
#
#   - navigation aux flèches, filtrage en tapant (aussi dans les descriptions :
#     « ls -<Tab> » puis « cach » trouve l'option des fichiers cachés) ;
#   - aperçu à droite : manuel de l'option, tldr de la commande, contenu du
#     fichier, arborescence du dossier ;
#   - un seul candidat : inséré directement, sans menu ;
#   - Maj+Tab : menu natif de fish (complete-and-search).

function __fzf_complete --description 'Tab : complétion dans fzf avec aperçu'
    set -l candidates (complete -C (commandline -cp))

    if test (count $candidates) -eq 0
        commandline -f complete
        return
    end

    set -l value
    if test (count $candidates) -eq 1
        set value (string split -f1 \t -- $candidates[1])
    else
        set -l words (commandline -xpc)
        set -l preview complete-preview '{1}'
        set -l label commandes
        if test (count $words) -gt 0
            set -a preview (string escape -- $words[1..2])
            set label (string join ' ' -- $words[1..2])
        end

        # Thème, aperçu et raccourcis (Ctrl+/ : aperçu, Maj+↑↓ : défiler) : ~/.config/fzf/fzfrc
        set value (
            __fzf_complete_lines $candidates \
                | fzf --ansi \
                    --height=60% \
                    --delimiter=\t \
                    --with-nth=2,3 \
                    --accept-nth=1 \
                    --tabstop=4 \
                    --border-label=" $label " \
                    --prompt="❯ $(commandline -ct)" \
                    --preview="$preview" \
                    --bind='focus:transform-preview-label:printf " %s " {1}' \
                | string split -f1 \t
        )
        if test -z "$value"
            commandline -f repaint
            return
        end
    end

    # Échappe le candidat, sauf un préfixe ~ ou $VAR qui doit rester interprété.
    set -l insert
    if string match -qr '^[~$]' -- $value
        set insert $value
    else
        set insert (string escape --no-quoted -- $value)
    end
    # Pas d'espace après un dossier ou une option qui attend sa valeur (--opt=).
    string match -qr '[/=]$' -- $value; or set insert "$insert "

    commandline -t -- $insert
    commandline -f repaint
end

# Lignes « valeur \t affichage \t description » : la valeur est insérée, l'affichage
# reprend les icônes et couleurs d'eza pour les fichiers et dossiers existants.
function __fzf_complete_lines
    set -l values
    set -l descriptions
    for candidate in $argv
        set -l parts (string split -m1 \t -- $candidate)
        set -a values $parts[1]
        set -a descriptions "$parts[2]"
    end

    set -l displays $values
    if command -q eza
        set -l indexes
        set -l paths
        for i in (seq (count $values))
            set -l p (string replace -r '^~(?=/|$)' $HOME -- $values[$i])
            if test -e "$p"
                set -a indexes $i
                set -a paths $p
            end
        end
        if set -q paths[1]
            set -l shown (eza -1d --icons=always --color=always --sort=none -- $paths 2>/dev/null)
            if test (count $shown) -eq (count $paths)
                for j in (seq (count $indexes))
                    set displays[$indexes[$j]] $shown[$j]
                end
            end
        end
    end

    set -l dim (set_color brblack)
    set -l normal (set_color normal)
    for i in (seq (count $values))
        printf '%s\t%s\t%s\n' $values[$i] $displays[$i] "$dim$descriptions[$i]$normal"
    end
end

# F1 : aide-mémoire tldr de la commande en cours (sous-commande d'abord),
# affiché au-dessus du prompt sans perdre la ligne.
function __tldr_current --description 'F1 : tldr de la commande en cours'
    set -l words (commandline -xp)
    test (count $words) -gt 0; or return

    echo
    if not command -q tldr
        echo 'tldr absent : sudo pacman -S tealdeer && tldr --update'
    else if set -q words[2]; and not string match -q -- '-*' $words[2]; and tldr --quiet --color always -- $words[1]-$words[2] 2>/dev/null
    else if not tldr --quiet --color always -- $words[1] 2>/dev/null
        whatis -- $words[1] 2>/dev/null; or echo "Pas de page tldr pour $words[1] (Alt+H : manuel)"
    end
    commandline -f repaint
end
