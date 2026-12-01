# Widget « ? » : langage naturel → commande shell, via Claude Code.
# Remplace le « ? » d'Atuin AI (retiré dans atuin 18.25).
#
#   ?  sur une ligne vide → tape ta demande →
#      - une commande est proposée dans la ligne (rien ne s'exécute sans Entrée) ;
#      - ou, si tu poses une question, la réponse s'affiche au-dessus du prompt.
#   ?  ailleurs → insère un « ? » normal.
#
# Claude reçoit la dernière commande, son code de retour et sa sortie
# (capturée par Atuin), ce qui permet « explique cette erreur », « corrige ça »…
#
# Réglages (set -U pour les rendre permanents) :
#   AI_CMD_MODEL        modèle Claude (défaut : haiku)
#   AI_CMD_LAST_OUTPUT  0 = ne pas envoyer la sortie de la dernière commande (défaut : 1)
#   AI_CMD_HISTORY      1 = Claude peut fouiller tout l'historique via `atuin mcp`
#                       (plus pertinent, mais plus lent). Défaut : 0.

command -q claude; or return

set -q AI_CMD_MODEL; or set -g AI_CMD_MODEL haiku
set -q AI_CMD_LAST_OUTPUT; or set -g AI_CMD_LAST_OUTPUT 1
set -q AI_CMD_HISTORY; or set -g AI_CMD_HISTORY 0

# --- Mémorise la dernière commande -----------------------------------------
# Atuin efface ATUIN_HISTORY_ID après chaque commande : on garde une copie.
function _ai_track_history_id --on-variable ATUIN_HISTORY_ID
    test -n "$ATUIN_HISTORY_ID"; and set -g __ai_last_history_id $ATUIN_HISTORY_ID
end

function _ai_track_last_command --on-event fish_postexec
    set -l s $status
    test -n "$(string trim -- "$argv[1]")"; or return
    set -g __ai_last_status $s
    set -g __ai_last_command $argv[1]
end

# Sortie capturée par Atuin pour la dernière commande (via son serveur MCP).
function _ai_last_output
    test -n "$__ai_last_history_id"; or return 1
    command -q atuin; and command -q python3; or return 1
    string match -qr '^[0-9a-fA-F-]+$' -- $__ai_last_history_id; or return 1

    printf '%s\n' \
        '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"fish-ai","version":"1"}}}' \
        '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
        '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"atuin_output","arguments":{"history_id":"'$__ai_last_history_id'"}}}' \
        | timeout 5 atuin mcp 2>/dev/null \
        | python3 -I -c '
import json, re, sys
for line in sys.stdin:
    try:
        msg = json.loads(line)
    except ValueError:
        continue
    if msg.get("id") != 2:
        continue
    text = "".join(c.get("text", "") for c in msg.get("result", {}).get("content", []))
    text = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", text)
    if not text or text.startswith("No captured output"):
        sys.exit(1)
    lines = text.splitlines()
    if len(lines) > 150:
        lines = ["[… %d lignes coupées …]" % (len(lines) - 150)] + lines[-150:]
    out = "\n".join(lines)
    print(out[-10000:])
    sys.exit(0)
sys.exit(1)
'
end

# --- Appel à Claude -----------------------------------------------------------
function _ai_cmd_generate --description 'Traduit une demande en commande fish via Claude'
    set -l request (string join ' ' -- $argv)
    set -l system "Tu es un assistant shell intégré au terminal (fish, Arch Linux). \
Si l'utilisateur demande une action, réponds uniquement par UNE commande fish exécutable : \
pas d'explication, pas de bloc Markdown, pas de backticks, syntaxe fish (pas bash) ; \
plusieurs étapes s'enchaînent sur une ligne avec ; ou and. \
Si l'utilisateur pose une question (expliquer une erreur, résumer une sortie, etc.) ou si \
la demande est impossible ou ambiguë, réponds en texte court en français dont CHAQUE ligne \
commence par « # ». Tu reçois la dernière commande exécutée et sa sortie quand elles sont \
disponibles : sers-t'en pour répondre aux demandes qui y font référence."

    set -l args -p --model $AI_CMD_MODEL --output-format text --no-session-persistence \
        --disable-slash-commands --strict-mcp-config --tools ''

    if test "$AI_CMD_HISTORY" = 1; and command -q atuin
        set system "$system Tu peux utiliser les outils atuin pour consulter l'historique \
shell de l'utilisateur et t'inspirer des commandes qu'il utilise déjà."
        set -a args --mcp-config '{"mcpServers":{"atuin":{"command":"atuin","args":["mcp"]}}}' \
            --allowedTools mcp__atuin
    end
    set -a args --system-prompt $system

    set -l context "Répertoire courant : $PWD"
    if git rev-parse --is-inside-work-tree &>/dev/null
        set context "$context (dépôt git)"
    end
    if set -q __ai_last_command
        set context "$context
Dernière commande : $__ai_last_command
Code de retour : $__ai_last_status"
        if test "$AI_CMD_LAST_OUTPUT" = 1
            set -l output (_ai_last_output | string collect)
            if test -n "$output"
                set context "$context
Sortie de la dernière commande :
<<<
$output
>>>"
            else
                set context "$context
(sortie non capturée)"
            end
        end
    end

    claude $args -- "$context

Demande : $request" </dev/null
end

# --- Widget -------------------------------------------------------------------
function _ai_question_mark --description 'Widget ? : demande en langage naturel'
    set -l buf (commandline -b)
    if test -n "$buf"
        commandline -i '?'
        return
    end

    echo
    read -l -P (set_color magenta)'✦ ai › '(set_color normal) request </dev/tty
    or begin
        commandline -f repaint
        return
    end
    if test -z "$(string trim -- "$request")"
        commandline -f repaint
        return
    end

    printf '%s… réflexion%s' (set_color brblack) (set_color normal) >/dev/tty
    set -l out (_ai_cmd_generate $request 2>&1 | string collect)
    set -l rc $pipestatus[1]
    printf '\r\033[K' >/dev/tty

    # Nettoie un éventuel bloc Markdown et les espaces autour.
    set out (string replace -r '^\s*```[a-z]*\n' '' -- $out | string replace -r '\n```\s*$' '' | string trim | string collect)

    if test $rc -ne 0; or test -z "$out"
        printf '%sai : échec de claude%s\n%s\n' (set_color red) (set_color normal) "$out" >/dev/tty
        commandline -f repaint
        return
    end

    # Réponse en texte (lignes « # … ») : on l'affiche au lieu de l'insérer.
    if string match -q '#*' -- $out
        set_color cyan
        string split \n -- $out | string replace -r '^#\s?' ''
        set_color normal
        commandline -f repaint
        return
    end

    commandline -r -- $out
    commandline -f repaint
end

bind '?' _ai_question_mark
bind -M insert '?' _ai_question_mark
