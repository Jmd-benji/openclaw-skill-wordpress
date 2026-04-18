#!/bin/bash
# WordPress Skill — Auth helper
# Reads credentials from config and provides HTTP auth headers

CONFIG_FILE="${WP_CONFIG:-$HOME/.openclaw/workspace/wordpress-skill/config.json}"
LOG_FILE="${WP_LOG:-$HOME/.openclaw/workspace/.wordpress.log}"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Load config
load_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        echo "❌ Config non trouvée: $CONFIG_FILE"
        echo "Créez config.json à partir de config.example.json"
        exit 1
    fi
    
    WP_URL=$(jq -r '.wordpress.url // empty' "$CONFIG_FILE")
    WP_USER=$(jq -r '.wordpress.username // empty' "$CONFIG_FILE")
    WP_PASS=$(jq -r '.wordpress.app_password // empty' "$CONFIG_FILE")
    WP_TIMEOUT=$(jq -r '.wordpress.timeout // 30' "$CONFIG_FILE")
    
    if [[ -z "$WP_URL" || -z "$WP_USER" || -z "$WP_PASS" ]]; then
        echo "❌ Config incomplète. Vérifiez url, username, app_password."
        exit 1
    fi
    
    # Remove trailing slash
    WP_URL="${WP_URL%/}"
}

# Build auth header (Application Passwords)
auth_header() {
    echo -n "$WP_USER:$WP_PASS" | base64
}

# Make authenticated request
wp_request() {
    local method="$1"
    local endpoint="$2"
    local data="${3:-}"
    
    local url="${WP_URL}/wp-json/wp/v2${endpoint}"
    local args=(
        -s
        -X "$method"
        -H "Authorization: Basic $(auth_header)"
        -H "Content-Type: application/json"
        --max-time "$WP_TIMEOUT"
        -w "\n%{http_code}"
    )
    
    if [[ -n "$data" ]]; then
        args+=(-d "$data")
    fi
    
    log "$method $url"
    local response
    response=$(curl "${args[@]}" "$url" 2>&1)
    local http_code
    http_code=$(echo "$response" | tail -1)
    local body
    body=$(echo "$response" | sed '$d')
    
    case "$http_code" in
        200|201) echo "$body" ;;
        401) echo "❌ Erreur 401: Authentification échouée. Vérifiez vos credentials." >&2; exit 1 ;;
        403) echo "❌ Erreur 403: Accès interdit. Permissions insuffisantes." >&2; exit 1 ;;
        404) echo "❌ Erreur 404: Ressource non trouvée." >&2; exit 1 ;;
        500) echo "❌ Erreur 500: Erreur serveur WordPress." >&2; exit 1 ;;
        000) echo "❌ Timeout ou serveur inaccessible." >&2; exit 1 ;;
        *)   echo "⚠️ HTTP $http_code: $body" >&2; exit 1 ;;
    esac
}

# Test connection
wp_test() {
    load_config
    local result
    result=$(curl -s -o /dev/null -w "%{http_code}" \
        -H "Authorization: Basic $(auth_header)" \
        "${WP_URL}/wp-json/wp/v2/posts?per_page=1" \
        --max-time "$WP_TIMEOUT" 2>&1)
    
    if [[ "$result" == "200" ]]; then
        echo "✅ Connexion OK: ${WP_URL}"
        echo "   User: ${WP_USER}"
        log "Connection test OK"
    else
        echo "❌ Connexion échouée (HTTP $result)"
        log "Connection test FAILED: HTTP $result"
        exit 1
    fi
}
