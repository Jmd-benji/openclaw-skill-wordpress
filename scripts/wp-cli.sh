#!/bin/bash
# WordPress CLI — OpenClaw Skill
# Gestion articles, pages, médias, commentaires, catégories, tags via WP REST API v2

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/auth.sh"

HUMANIZE_SKILL="$HOME/.openclaw/workspace/skills/humanize-text/SKILL.md"

# Apply humanize-text skill transformations to content
humanize_text() {
    local text="$1"
    # Strip HTML tags for processing, keep structure markers
    local clean
    clean=$(echo "$text" | sed 's/<h[1-6][^>]*>/\n===/g; s/<\/h[1-6]>/===\n/g; s/<li>/- /g; s/<\/li>/\n/g; s/<[^>]*>//g' | sed '/^$/d')
    
    # Apply humanize transformations via Python
    python3 << PYEOF
import re, sys

text = """$clean"""

# 1. Replace em-dashes and en-dashes
text = text.replace('—', ', ').replace('–', ', ')

# 2. Kill dead phrases
dead = [
    'il est important de noter que', 'il convient de noter', 'il faut souligner',
    'plongeons dans', 'approfondissons', 'dans le monde de', 'dans le domaine de',
    'en fin de compte', 'en résumé', 'de plus', 'par conséquent',
    'il est à noter que', 'sachez que', 'gardez à l\'esprit',
    'révolutionnaire', 'révolutionnaire', 'innovant', 'sans précédent',
    'témoin de', 'pilier de', 'catalyseur', 'sans pareil', 'myriade',
    'mettre en oeuvre', 'faciliter', 'optimiser', 'streamliner',
    'par ailleurs', 'en outre', 'dès lors', 'néanmoins',
]
for phrase in dead:
    text = text.replace(phrase, '')

# 3. Simplify vocabulary
swaps = {
    'utiliser ': 'utiliser ':
    'mettre en place': 'configurer',
    'complet ': 'complet ':
    'robuste': 'solide',
    'transparente': 'simple',
    'susceptible de': 'peut',
    'afin de': 'pour',
    'en raison de': 'à cause de',
    'du fait que': 'parce que',
}
for ai_w, human_w in swaps.items():
    text = text.replace(ai_w, human_w)

# 4. Add contractions and vary rhythm
# Already mostly done in French

# 5. Clean extra whitespace
text = re.sub(r'\n{3,}', '\n\n', text)
text = text.strip()

print(text)
PYEOF
}

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ─── POSTS ───

posts_list() {
    local status="${1:-publish}"
    local per_page="${2:-10}"
    local search="${3:-}"
    local args="?per_page=$per_page&orderby=date&order=desc"
    [[ -n "$status" ]] && args+="&status=$status"
    [[ -n "$search" ]] && args+="&search=$(python3 -c "import urllib.parse; print(urllib.parse.quote('$search'))")"
    
    wp_request "GET" "/posts${args}" | jq -r '.[] | "[\(.id)] \(.status) | \(.title.rendered) | \(.date | split("T")[0])"'
}

post_get() {
    local id="$1"
    wp_request "GET" "/posts/$id" | jq '{
        id, status, date, modified,
        title: .title.rendered,
        excerpt: .excerpt.rendered,
        content: .content.rendered,
        categories, tags,
        author: .author,
        comment_status, ping_status,
        link
    }'
}

post_create() {
    local title="${1:?Titre requis}"
    local content="${2:-}"
    local status="${3:-draft}"
    local categories="${4:-}"
    local tags="${5:-}"
    local humanize="${6:-false}"
    
    # Humanize content if requested
    if [[ "$humanize" == "true" ]]; then
        content=$(humanize_text "$content")
    fi
    
    local data="{\"title\":\"$(echo "$title" | sed 's/"/\\"/g')\",\"content\":\"$(echo "$content" | sed 's/"/\\"/g')\",\"status\":\"$status\""
    [[ -n "$categories" ]] && data+=",\"categories\":[$categories]"
    [[ -n "$tags" ]] && data+=",\"tags\":[$tags]"
    data+="}"
    
    local result
    result=$(wp_request "POST" "/posts" "$data")
    local new_id
    new_id=$(echo "$result" | jq -r '.id')
    echo -e "${GREEN}✅ Article créé:${NC} [$new_id] $title ($status)"
    log "Post created: $new_id - $title"
}

post_edit() {
    local id="${1:?ID requis}"
    shift
    local data="{"
    local first=true
    
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --title)   
                [[ "$first" == "false" ]] && data+=","
                data+="\"title\":\"$(echo "$2" | sed 's/"/\\"/g')\""
                first=false; shift 2 ;;
            --content)  
                [[ "$first" == "false" ]] && data+=","
                data+="\"content\":\"$(echo "$2" | sed 's/"/\\"/g')\""
                first=false; shift 2 ;;
            --status)   
                [[ "$first" == "false" ]] && data+=","
                data+="\"status\":\"$2\""
                first=false; shift 2 ;;
            --categories)
                [[ "$first" == "false" ]] && data+=","
                data+="\"categories\":[$2]"
                first=false; shift 2 ;;
            --tags)
                [[ "$first" == "false" ]] && data+=","
                data+="\"tags\":[$2]"
                first=false; shift 2 ;;
            *) shift ;;
        esac
    done
    data+="}"
    
    wp_request "PUT" "/posts/$id" "$data" | jq '{id, status, title: .title.rendered, modified}'
    log "Post edited: $id"
}

post_delete() {
    local id="${1:?ID requis}"
    local force="${2:-false}"
    local args=""
    [[ "$force" == "true" ]] && args="?force=true"
    
    wp_request "DELETE" "/posts/$id${args}" | jq '{deleted: .deleted, previous: .previous.title.rendered}'
    echo -e "${RED}🗑️ Article $id supprimé${NC}"
    log "Post deleted: $id"
}

# ─── PAGES ───

pages_list() {
    local per_page="${1:-10}"
    wp_request "GET" "/pages?per_page=$per_page&orderby=date&order=desc" | jq -r '.[] | "[\(.id)] \(.status) | \(.title.rendered)"'
}

page_get() {
    local id="$1"
    wp_request "GET" "/pages/$id" | jq '{id, status, title: .title.rendered, content: .content.rendered, link}'
}

page_create() {
    local title="${1:?Titre requis}"
    local content="${2:-}"
    local status="${3:-draft}"
    local data="{\"title\":\"$(echo "$title" | sed 's/"/\\"/g')\",\"content\":\"$(echo "$content" | sed 's/"/\\"/g')\",\"status\":\"$status\"}"
    local result
    result=$(wp_request "POST" "/pages" "$data")
    local new_id
    new_id=$(echo "$result" | jq -r '.id')
    echo -e "${GREEN}✅ Page créée:${NC} [$new_id] $title ($status)"
}

page_delete() {
    local id="${1:?ID requis}"
    wp_request "DELETE" "/pages/$id?force=true" | jq '{deleted: .deleted}'
    echo -e "${RED}🗑️ Page $id supprimée${NC}"
}

# ─── COMMENTS ───

comments_list() {
    local status="${1:-any}"
    local per_page="${2:-20}"
    wp_request "GET" "/comments?per_page=$per_page&orderby=date&order=desc&status=$status" | jq -r '.[] | "[\(.id)] \(.status) | \(.author_name) sur post #\(.post) | \(.date | split("T")[0])"' 
}

comment_approve() {
    local id="${1:?ID requis}"
    wp_request "PUT" "/comments/$id" '{"status":"approved"}' | jq '{id, status}'
    echo -e "${GREEN}✅ Commentaire $id approuvé${NC}"
}

comment_reject() {
    local id="${1:?ID requis}"
    wp_request "PUT" "/comments/$id" '{"status":"hold"}' | jq '{id, status}'
    echo -e "${YELLOW}⏸️ Commentaire $id rejeté (en attente)${NC}"
}

comment_reply() {
    local id="${1:?ID commentaire requis}"
    local content="${2:?Contenu requis}"
    # Get post id from comment
    local post_id
    post_id=$(wp_request "GET" "/comments/$id" | jq -r '.post')
    local data="{\"post\":$post_id,\"content\":\"$(echo "$content" | sed 's/"/\\"/g')\",\"parent\":$id}"
    wp_request "POST" "/comments" "$data" | jq '{id, post, parent: .parent}'
    echo -e "${GREEN}✅ Réponse publiée${NC}"
}

comment_delete() {
    local id="${1:?ID requis}"
    wp_request "DELETE" "/comments/$id?force=true" | jq '{deleted: .deleted}'
    echo -e "${RED}🗑️ Commentaire $id supprimé${NC}"
}

# ─── CATEGORIES & TAGS ───

categories_list() {
    wp_request "GET" "/categories?per_page=50" | jq -r '.[] | "[\(.id)] \(.name) (\(.count) articles)"'
}

category_create() {
    local name="${1:?Nom requis}"
    local slug="${2:-}"
    local data="{\"name\":\"$name\""
    [[ -n "$slug" ]] && data+=",\"slug\":\"$slug\""
    data+="}"
    wp_request "POST" "/categories" "$data" | jq '{id, name, slug}'
    echo -e "${GREEN}✅ Catégorie créée${NC}"
}

tags_list() {
    wp_request "GET" "/tags?per_page=50" | jq -r '.[] | "[\(.id)] \(.name) (\(.count) articles)"'
}

tag_create() {
    local name="${1:?Nom requis}"
    wp_request "POST" "/tags" "{\"name\":\"$name\"}" | jq '{id, name, slug}'
    echo -e "${GREEN}✅ Tag créé${NC}"
}

# ─── MEDIA ───

media_upload() {
    local file="${1:?Chemin fichier requis}"
    local post_id="${2:-}"
    
    if [[ ! -f "$file" ]]; then
        echo "❌ Fichier non trouvé: $file"
        exit 1
    fi
    
    local url="${WP_URL}/wp-json/wp/v2/media"
    local args=(
        -s -X POST
        -H "Authorization: Basic $(auth_header)"
        -H "Content-Disposition: attachment; filename=$(basename "$file")"
        --data-binary "@$file"
        --max-time "$WP_TIMEOUT"
    )
    [[ -n "$post_id" ]] && args+=(-F "post=$post_id")
    
    local result
    result=$(curl "${args[@]}" "$url")
    local media_id
    media_id=$(echo "$result" | jq -r '.id // empty')
    
    if [[ -n "$media_id" ]]; then
        echo -e "${GREEN}✅ Média uploadé:${NC} [$media_id] $(basename "$file")"
        echo "$result" | jq '{id, source_url, media_type}'
    else
        echo "❌ Erreur upload: $result"
    fi
}

# ─── USERS ───

users_list() {
    wp_request "GET" "/users?per_page=20" | jq -r '.[] | "[\(.id)] \(.name) — \(.slug) (\(.roles | join(", ")))"'
}

user_get() {
    local id="${1:?ID requis}"
    wp_request "GET" "/users/$id" | jq '{id, name, slug, email, roles, description, link}'
}

# ─── SEARCH ───

search_content() {
    local query="${1:?Recherche requise}"
    local type="${2:-post}"
    local encoded
    encoded=$(python3 -c "import urllib.parse; print(urllib.parse.quote('$query'))")
    wp_request "GET" "/search?search=$encoded&type=$type" | jq -r '.[] | "[\(.id)] \(.subtype) | \(.title)"'
}

# ─── CLI ENTRY POINT ───

usage() {
    cat <<EOF
WordPress CLI — OpenClaw Skill

Usage: wp.sh <command> [args]

📊 Posts:
  posts [status] [limit] [search]    Lister les articles (status: publish|draft|any)
  post <id>                          Lire un article
  create-post <title> [content] [status] [cats] [tags]
  edit-post <id> [--title X] [--content X] [--status X] [--categories X] [--tags X]
  delete-post <id>                   Supprimer un article

📄 Pages:
  pages [limit]                      Lister les pages
  page <id>                          Lire une page
  create-page <title> [content] [status]
  delete-page <id>                   Supprimer une page

💬 Commentaires:
  comments [status] [limit]          Lister (status: hold|approved|spam|any)
  approve <id>                       Approuver
  reject <id>                        Rejeter (mettre en attente)
  reply <id> <content>               Répondre à un commentaire
  delete-comment <id>                Supprimer

🏷️ Taxonomie:
  categories                         Lister catégories
  create-category <name> [slug]      Créer catégorie
  tags                               Lister tags
  create-tag <name>                  Créer tag

🖼️ Média:
  upload <file> [post-id]            Uploader un fichier

👥 Utilisateurs:
  users                              Lister utilisateurs
  user <id>                          Infos d'un utilisateur

🔍 Recherche:
  search <query> [type]              Rechercher (type: post|page|any)

🔧 Config:
  test                               Tester la connexion

EOF
}

# Parse command
load_config

case "${1:-}" in
    posts)          shift; posts_list "${1:-publish}" "${2:-10}" "${3:-}" ;;
    post)           shift; post_get "$1" ;;
    create-post)    shift; post_create "${1:?}" "${2:-}" "${3:-draft}" "${4:-}" "${5:-}" "${6:-false}" ;;
    edit-post)      shift; post_edit "$@" ;;
    delete-post)    shift; post_delete "$1" "${2:-false}" ;;
    pages)          shift; pages_list "${1:-10}" ;;
    page)           shift; page_get "$1" ;;
    create-page)    shift; page_create "${1:?}" "${2:-}" "${3:-draft}" ;;
    delete-page)    shift; page_delete "$1" ;;
    comments)       shift; comments_list "${1:-any}" "${2:-20}" ;;
    approve)        shift; comment_approve "$1" ;;
    reject)         shift; comment_reject "$1" ;;
    reply)          shift; comment_reply "$1" "$2" ;;
    delete-comment) shift; comment_delete "$1" ;;
    categories)     categories_list ;;
    create-category) shift; category_create "${1:?}" "${2:-}" ;;
    tags)           tags_list ;;
    create-tag)     shift; tag_create "${1:?}" ;;
    upload)         shift; media_upload "$1" "${2:-}" ;;
    users)          users_list ;;
    user)           shift; user_get "$1" ;;
    search)         shift; search_content "${1:?}" "${2:-post}" ;;
    test)           wp_test ;;
    *)              usage ;;
esac
