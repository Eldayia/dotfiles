#!/usr/bin/env bash
# list-models.sh - liste tous les modeles disponibles sur tes fournisseurs
#
# Usage :
#   bash scripts/list-models.sh                 # liste tout, groupe par fournisseur
#   bash scripts/list-models.sh --plain         # une ligne par modele : fournisseur/modele
#   bash scripts/list-models.sh --check DIR     # liste + verifie les modeles utilises dans la config
#   bash scripts/list-models.sh --api-only      # ignore "opencode models", interroge les API
#   bash scripts/list-models.sh --save FICHIER  # ecrit aussi la liste brute dans FICHIER
#
# Cles API : lues dans les variables d'environnement si elles existent,
# sinon dans le auth.json d'OpenCode (rempli par /connect ou opencode auth login).
#   OPENCODE_GO_KEY  ZAI_KEY  KIMI_KEY
#
# Ollama : machines a interroger (noms Tailscale ou IP), separees par des espaces
#   OLLAMA_HOSTS="desktop laptop"   (port 11434 par defaut)

set -u

# --- reglages ------------------------------------------------------------

AUTH_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/opencode/auth.json"
OLLAMA_HOSTS="${OLLAMA_HOSTS:-desktop laptop}"
OLLAMA_PORT="${OLLAMA_PORT:-11434}"
TIMEOUT=8

# id_provider_opencode | url_liste_modeles | variable_env_cle
PROVIDERS=(
    "opencode-go|https://opencode.ai/zen/go/v1/models|OPENCODE_GO_KEY"
    "zai-coding-plan|https://api.z.ai/api/coding/paas/v4/models|ZAI_KEY"
    "kimi-for-coding|https://api.kimi.ai/coding/v1/models|KIMI_KEY"
)

# --- arguments -----------------------------------------------------------

PLAIN=0
API_ONLY=0
CHECK_DIR=""
SAVE_FILE=""

while [ $# -gt 0 ]; do
    case "$1" in
        --plain)    PLAIN=1 ;;
        --api-only) API_ONLY=1 ;;
        --check)    shift; CHECK_DIR="${1:-}" ;;
        --save)     shift; SAVE_FILE="${1:-}" ;;
        -h|--help)  sed -n '2,17p' "$0"; exit 0 ;;
        *)          echo "Option inconnue : $1" >&2; exit 2 ;;
    esac
    shift
done

# --- affichage -----------------------------------------------------------

if [ -t 1 ] && [ "$PLAIN" -eq 0 ]; then
    C_OK=$'\e[32m'; C_KO=$'\e[31m'; C_WARN=$'\e[33m'; C_HEAD=$'\e[1;36m'; C_END=$'\e[0m'
else
    C_OK=""; C_KO=""; C_WARN=""; C_HEAD=""; C_END=""
fi

info() { [ "$PLAIN" -eq 1 ] || printf '%s\n' "$*" >&2; }
warn() { printf '%s[ !! ]%s %s\n' "$C_WARN" "$C_END" "$*" >&2; }

# --- dependances ---------------------------------------------------------

for cmd in curl jq; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Il manque $cmd (sudo pacman -S $cmd)" >&2
        exit 1
    fi
done

ALL_MODELS="$(mktemp)"
trap 'rm -f "$ALL_MODELS"' EXIT

# Ajoute des lignes "fournisseur/modele" a la liste globale
add_models() {
    local provider="$1"
    while IFS= read -r m; do
        [ -n "$m" ] && printf '%s/%s\n' "$provider" "$m" >> "$ALL_MODELS"
    done
}

# --- cle d'un fournisseur ------------------------------------------------

get_key() {
    local provider="$1" envvar="$2" key=""
    key="${!envvar:-}"
    if [ -z "$key" ] && [ -f "$AUTH_FILE" ]; then
        key="$(jq -r --arg p "$provider" \
            '.[$p] | if type == "object" then (.key // .access // empty) else empty end' \
            "$AUTH_FILE" 2>/dev/null)"
    fi
    printf '%s' "$key"
}

# --- 1. ce que voit OpenCode ---------------------------------------------

USED_OPENCODE=0
if [ "$API_ONLY" -eq 0 ] && command -v opencode >/dev/null 2>&1; then
    OUT="$(opencode models 2>/dev/null)"
    if [ $? -eq 0 ] && [ -n "$OUT" ]; then
        # garde uniquement les lignes au format fournisseur/modele
        printf '%s\n' "$OUT" | grep -E '^[A-Za-z0-9._-]+/[^ ]+$' >> "$ALL_MODELS"
        if [ -s "$ALL_MODELS" ]; then
            USED_OPENCODE=1
            info "Source : opencode models (tous les fournisseurs connectes)"
        fi
    else
        info "opencode models indisponible sur cette version, passage aux API."
    fi
fi

# --- 2. interrogation directe des API ------------------------------------

query_openai_style() {
    local provider="$1" url="$2" envvar="$3" key body code
    key="$(get_key "$provider" "$envvar")"

    if [ -n "$key" ]; then
        body="$(curl -s -m "$TIMEOUT" -w '\n%{http_code}' \
            -H "Authorization: Bearer $key" "$url")"
    else
        body="$(curl -s -m "$TIMEOUT" -w '\n%{http_code}' "$url")"
    fi
    code="${body##*$'\n'}"
    body="${body%$'\n'*}"

    if [ "$code" != "200" ]; then
        if [ -z "$key" ]; then
            warn "$provider : HTTP $code, pas de cle trouvee ($envvar ou auth.json)"
        else
            warn "$provider : HTTP $code sur $url"
        fi
        return
    fi

    printf '%s' "$body" | jq -r '(.data // .models // [])[] | (.id // .name // empty)' \
        2>/dev/null | add_models "$provider"
}

query_ollama() {
    local host="$1" url body
    url="http://$host:$OLLAMA_PORT/api/tags"
    body="$(curl -s -m "$TIMEOUT" "$url")" || { warn "ollama-$host : injoignable ($url)"; return; }
    [ -n "$body" ] || { warn "ollama-$host : reponse vide"; return; }
    printf '%s' "$body" | jq -r '.models[]?.name' 2>/dev/null | add_models "ollama-$host"
}

if [ "$USED_OPENCODE" -eq 0 ]; then
    info "Source : API des fournisseurs"
    for entry in "${PROVIDERS[@]}"; do
        IFS='|' read -r p url envvar <<< "$entry"
        query_openai_style "$p" "$url" "$envvar"
    done
    for h in $OLLAMA_HOSTS; do
        query_ollama "$h"
    done
    info "Non interroges en mode API (abonnements OAuth) : openai, github-copilot, claude-agent."
    info "Pour eux, utilise /models dans OpenCode."
fi

LC_ALL=C sort -u -o "$ALL_MODELS" "$ALL_MODELS"

if [ ! -s "$ALL_MODELS" ]; then
    echo "Aucun modele trouve." >&2
    exit 1
fi

[ -n "$SAVE_FILE" ] && cp "$ALL_MODELS" "$SAVE_FILE"

# --- affichage de la liste -----------------------------------------------

if [ "$PLAIN" -eq 1 ]; then
    cat "$ALL_MODELS"
else
    current=""
    while IFS= read -r line; do
        prov="${line%%/*}"
        model="${line#*/}"
        if [ "$prov" != "$current" ]; then
            count="$(grep -c "^$prov/" "$ALL_MODELS")"
            printf '\n%s%s%s (%s)\n' "$C_HEAD" "$prov" "$C_END" "$count"
            current="$prov"
        fi
        printf '  %s\n' "$model"
    done < "$ALL_MODELS"
    printf '\nTotal : %s modeles\n' "$(wc -l < "$ALL_MODELS")"
fi

# --- 3. verification de la config (optionnel) ----------------------------

if [ -n "$CHECK_DIR" ]; then
    [ -d "$CHECK_DIR" ] || { echo "Dossier introuvable : $CHECK_DIR" >&2; exit 2; }
    printf '\n%sModeles utilises dans %s%s\n' "$C_HEAD" "$CHECK_DIR" "$C_END"

    USED="$(grep -rhoE '(model|small_model)"?[[:space:]]*[:=][[:space:]]*"?[A-Za-z0-9._-]+/[A-Za-z0-9._:-]+' \
        "$CHECK_DIR" --include='*.md' --include='*.json' --include='*.jsonc' 2>/dev/null \
        | grep -oE '[A-Za-z0-9._-]+/[A-Za-z0-9._:-]+$' | sort -u)"

    KO=0
    while IFS= read -r ref; do
        [ -n "$ref" ] || continue
        base="${ref%%#*}"   # retire une variante du type #high
        prov="${base%%/*}"
        if grep -qxF "$base" "$ALL_MODELS"; then
            printf '  %s[ OK ]%s %s\n' "$C_OK" "$C_END" "$ref"
        elif ! grep -q "^$prov/" "$ALL_MODELS"; then
            printf '  %s[ ?? ]%s %s (fournisseur %s non liste)\n' "$C_WARN" "$C_END" "$ref" "$prov"
        else
            KO=$((KO + 1))
            printf '  %s[ KO ]%s %s\n' "$C_KO" "$C_END" "$ref"
            short="${base#*/}"
            short="${short%%[-.]*}"
            grep "^$prov/" "$ALL_MODELS" | grep -i -- "$short" | head -5 \
                | sed 's/^/         proche : /'
        fi
    done <<< "$USED"

    [ "$KO" -eq 0 ] || exit 3
fi
