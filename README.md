# 📝 WordPress Skill for OpenClaw

Skill OpenClaw pour gérer un site WordPress via REST API v2. Articles, pages, médias, commentaires, catégories, tags, recherche et utilisateurs.

**Aucun plugin WordPress requis.** Utilise l'API REST native + Application Passwords.

## ✨ Fonctionnalités

- **Posts** — CRUD complet (créer, lire, modifier, supprimer, brouillons)
- **Pages** — CRUD complet
- **Commentaires** — Liste, modération (approuver/rejeter), réponse, suppression
- **Catégories & Tags** — Création et organisation
- **Médias** — Upload de fichiers et attachement aux articles
- **Utilisateurs** — Liste et infos de profil
- **Recherche** — Recherche full-text dans le contenu
- **Humanize** — Intégration du skill `humanize-text` pour un rendu plus naturel

## 📋 Prérequis

- `curl` + `jq`
- WordPress 5.6+ avec REST API activée (par défaut)
- Application Password généré (Admin → Profil → Mots de passe d'application)

## ⚙️ Installation

```bash
# Cloner dans votre workspace OpenClaw
git clone https://github.com/Jmd-benji/openclaw-skill-wordpress.git wordpress-skill
```

## 🔧 Configuration

Copier `config.example.json` en `config.json` et remplir :

```json
{
  "wordpress": {
    "url": "https://your-site.com",
    "username": "your-username",
    "app_password": "xxxx xxxx xxxx xxxx xxxx xxxx",
    "timeout": 30
  }
}
```

## 🚀 Utilisation

```bash
SCRIPTS="wordpress-skill/scripts"

# Tester la connexion
bash $SCRIPTS/wp-cli.sh test

# Articles
bash $SCRIPTS/wp-cli.sh posts                    # Lister les publiés
bash $SCRIPTS/wp-cli.sh posts draft              # Lister les brouillons
bash $SCRIPTS/wp-cli.sh post 42                  # Lire un article
bash $SCRIPTS/wp-cli.sh create-post "Titre" "Contenu"  # Créer un brouillon
bash $SCRIPTS/wp-cli.sh edit-post 42 --status publish   # Publier
bash $SCRIPTS/wp-cli.sh delete-post 42           # Supprimer

# Pages
bash $SCRIPTS/wp-cli.sh pages
bash $SCRIPTS/wp-cli.sh create-page "Titre" "Contenu"

# Commentaires
bash $SCRIPTS/wp-cli.sh comments hold            # En attente de modération
bash $SCRIPTS/wp-cli.sh approve 15               # Approuver
bash $SCRIPTS/wp-cli.sh reject 15                # Rejeter
bash $SCRIPTS/wp-cli.sh reply 15 "Merci !"       # Répondre

# Catégories & Tags
bash $SCRIPTS/wp-cli.sh categories
bash $SCRIPTS/wp-cli.sh create-category "Gaming"
bash $SCRIPTS/wp-cli.sh tags
bash $SCRIPTS/wp-cli.sh create-tag "PS5"

# Médias
bash $SCRIPTS/wp-cli.sh upload image.jpg         # Uploader
bash $SCRIPTS/wp-cli.sh upload image.jpg 42      # Attacher à l'article 42

# Recherche
bash $SCRIPTS/wp-cli.sh search "playstation"
```

## 📁 Structure

```
wordpress-skill/
├── SKILL.md                          # Documentation principale
├── scripts/
│   ├── wp-cli.sh                     # CLI wrapper API WordPress
│   └── auth.sh                       # Authentification + gestion erreurs
├── references/
│   ├── endpoints.md                  # Référence WP REST API v2
│   └── writing-guidelines.md         # Guidelines rédaction style humain
├── config.example.json               # Template de configuration
├── .gitignore                        # Exclut config.json et logs
└── README.md                         # Ce fichier
```

## 🛡️ Sécurité

- `config.json` est dans `.gitignore` — **jamais** de credentials dans le repo
- Authentification via Application Passwords (pas de plugin)
- Logs dans `~/.openclaw/workspace/.wordpress.log`

## 📄 Licence

MIT — Libre d'utilisation, modification et distribution.

---

_Développé avec ⚡ par [B.E.N Corp](https://github.com/Jmd-benji)_
