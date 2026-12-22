#!/usr/bin/env bash
# Barre d'état de Claude Code, assortie au prompt Starship (Catppuccin Mocha).
# Reçoit l'état de la session en JSON sur stdin ; se raccourcit selon $COLUMNS.
set -u

IFS=$'\x1f' read -r dir model effort agent ctx h5 h5_reset d7 < <(jq -r '
    def pct: if . == null then "" else floor end;
    [ .workspace.current_dir // .cwd // "", .model.display_name // "?", .effort.level // "", .agent.name // "",
      (.context_window.used_percentage // 0 | floor), (.rate_limits.five_hour.used_percentage | pct),
      .rate_limits.five_hour.resets_at // "", (.rate_limits.seven_day.used_percentage | pct)
    ] | map(tostring) | join("\u001f")')
[[ ${ctx-} =~ ^[0-9]+$ ]] || exit 0

# Ajoute du texte coloré à $out et sa version nue à $plain, pour mesurer la largeur.
add() { out+=$'\e[38;2;'"$1m$2"$'\e[0m'; plain+=$2; }
mauve='203;166;247' lavender='180;190;254' green='166;227;161' yellow='249;226;175'
peach='250;179;135' red='243;139;168' subtext='166;173;200' surface='88;91;112'
# Ajoute un pourcentage : vert, jaune dès 60, rouge dès 85.
level() { if (($1 >= 85)); then color=$red; elif (($1 >= 60)); then color=$yellow; else color=$green; fi; }
percent() { level "$1"; add "$color" "$1 %"; }
sep() { add "$surface" ' │ '; }

# Dossier : trois derniers niveaux, comme Starship.
path=${dir/#$HOME/\~}
IFS=/ read -ra parts <<<"$path"
((${#parts[@]} > 4)) && path="…/${parts[*]: -3:1}/${parts[*]: -2:1}/${parts[*]: -1:1}"

# Git : branche et compteurs, en une seule commande et sans verrou.
branch='' counts=''
if state=$(GIT_OPTIONAL_LOCKS=0 timeout 1 git -C "$dir" status --porcelain=v2 --branch 2>/dev/null); then
    read -r branch staged modified untracked ahead behind < <(awk '
        /^# branch.head/ {b=$3} /^# branch.ab/ {a=substr($3,2); d=substr($4,2)}
        /^[12]/ {if (substr($2,1,1)!=".") s++; if (substr($2,2,1)!=".") m++} /^u/ {m++} /^\?/ {u++}
        END {print b, s+0, m+0, u+0, a+0, d+0}' <<<"$state")
    ((ahead)) && counts+=" ⇡$ahead"
    ((behind)) && counts+=" ⇣$behind"
    ((staged)) && counts+=" +$staged"
    ((modified)) && counts+=" !$modified"
    ((untracked)) && counts+=" ?$untracked"
fi

# Barre de contexte de dix crans et temps avant remise à zéro du quota de 5 h.
filled=$(((ctx + 5) / 10)); ((filled > 10)) && filled=10
printf -v full '%*s' "$filled" ''; printf -v empty '%*s' $((10 - filled)) ''
reset=''
if [[ $h5_reset =~ ^[0-9]+$ ]]; then
    left=$(((h5_reset - EPOCHSECONDS) / 60))
    ((left > 0)) && printf -v reset '↻ %dh%02d' $((left / 60)) $((left % 60))
fi

# Plus $1 est grand, plus la barre est courte.
render() {
    local p=$path b=$branch
    out='' plain=''
    (($1 >= 3 && ${#b} > 20)) && b="${b:0:19}…"
    (($1 >= 4)) && p=${path##*/}
    add "$lavender" "$p"
    [[ $b ]] && add "$green" " git $b"
    [[ $counts ]] && (($1 < 6)) && add "$peach" "$counts"
    sep
    add "$mauve" "$model"
    [[ $effort ]] && (($1 < 5)) && add "$subtext" " $effort"
    [[ $agent ]] && add "$peach" " @$agent"
    sep
    (($1 < 5)) && add "$subtext" 'contexte '
    if (($1 < 2)); then
        level "$ctx"
        add "$color" "${full// /▰}"
        add "$surface" "${empty// /▱} "
    fi
    percent "$ctx"
    if [[ $h5 ]]; then
        sep
        add "$subtext" '5 h '
        percent "$h5"
        [[ $reset ]] && (($1 < 1)) && add "$subtext" " $reset"
    fi
    if [[ $d7 ]] && (($1 < 6)); then
        sep
        add "$subtext" '7 j '
        percent "$d7"
    fi
}

# Claude Code réserve quatre colonnes autour de la barre.
max=$((${COLUMNS:-120} - 4))
for step in 0 1 2 3 4 5 6; do
    render "$step"
    ((${#plain} <= max)) && break
done
printf '%s\n' "$out"
