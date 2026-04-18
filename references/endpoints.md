# Endpoints WP REST API v2 — Référence

## Base URL
`{wordpress_url}/wp-json/wp/v2`

## Authentification
```
Authorization: Basic base64(username:app_password)
```

## Posts

| Action | Méthode | Endpoint | Body |
|--------|---------|----------|------|
| Lister | GET | `/posts` | `?per_page=10&status=publish&orderby=date&order=desc&search=terme` |
| Lire | GET | `/posts/{id}` | — |
| Créer | POST | `/posts` | `{"title":"...","content":"...","status":"draft","categories":[1],"tags":[2]}` |
| Modifier | PUT | `/posts/{id}` | `{"title":"...","content":"...","status":"publish"}` |
| Supprimer | DELETE | `/posts/{id}` | `?force=true` (bypass trash) |

### Paramètres posts
- `status` : publish, draft, pending, private, future, trash
- `per_page` : max 100
- `categories` : IDs séparés par virgule
- `tags` : IDs séparés par virgule
- `search` : recherche full-text
- `date` : date ISO8601 pour publication programmée

## Pages

| Action | Méthode | Endpoint |
|--------|---------|----------|
| Lister | GET | `/pages` |
| Lire | GET | `/pages/{id}` |
| Créer | POST | `/pages` |
| Modifier | PUT | `/pages/{id}` |
| Supprimer | DELETE | `/pages/{id}` |

## Commentaires

| Action | Méthode | Endpoint | Body |
|--------|---------|----------|------|
| Lister | GET | `/comments` | `?status=hold|approved|spam` |
| Lire | GET | `/comments/{id}` | — |
| Modifier | PUT | `/comments/{id}` | `{"status":"approved"}` ou `{"status":"hold"}` |
| Supprimer | DELETE | `/comments/{id}` | `?force=true` |
| Créer (répondre) | POST | `/comments` | `{"post":ID,"content":"...","parent":ID}` |

## Catégories

| Action | Méthode | Endpoint | Body |
|--------|---------|----------|------|
| Lister | GET | `/categories` | `?per_page=50` |
| Créer | POST | `/categories` | `{"name":"...","slug":"..."}` |
| Modifier | PUT | `/categories/{id}` | `{"name":"..."}` |
| Supprimer | DELETE | `/categories/{id}` | `?force=true` |

## Tags

| Action | Méthode | Endpoint | Body |
|--------|---------|----------|------|
| Lister | GET | `/tags` | `?per_page=50` |
| Créer | POST | `/tags` | `{"name":"..."}` |
| Modifier | PUT | `/tags/{id}` | `{"name":"..."}` |
| Supprimer | DELETE | `/tags/{id}` | `?force=true` |

## Médias

| Action | Méthode | Endpoint | Headers |
|--------|---------|----------|---------|
| Lister | GET | `/media` | — |
| Uploader | POST | `/media` | `Content-Disposition: attachment; filename=...` + binary body |
| Attacher | POST | `/media/{id}` | `{"post":article_id}` |

## Utilisateurs

| Action | Méthode | Endpoint |
|--------|---------|----------|
| Lister | GET | `/users` |
| Lire | GET | `/users/{id}` |

## Recherche

| Action | Méthode | Endpoint |
|--------|---------|----------|
| Rechercher | GET | `/search?search=terme&type=post` |

## Codes d'erreur

| Code | Signification |
|------|---------------|
| 401 | Authentification échouée |
| 403 | Permissions insuffisantes |
| 404 | Ressource non trouvée |
| 400 | Requête invalide |
| 500 | Erreur serveur |
