# Plan : Skill WordPress — Spécifications Complètes

## 🎯 Objectif
Skill OpenClaw permettant à un agent de gérer un site WordPress via REST API v2. Générique, partageable (ClawHub/GitHub), utilisable par tout agent custom.

## 📁 Structure

```
wordpress/
├── SKILL.md              # Documentation principale (FR)
├── scripts/
│   ├── wp-cli.sh         # CLI wrapper pour les appels API
│   └── auth.sh           # Gestion authentification
└── references/
    └── endpoints.md      # Liste des endpoints WP REST API
```

## 🔧 Fonctionnalités

1. **Posts** — CRUD complet (créer, lire, modifier, supprimer)
2. **Pages** — CRUD complet
3. **Médias** — Upload et gestion des fichiers
4. **Commentaires** — Liste et modération
5. **Catégories & Tags** — Création et organisation
6. **Recherche** — Recherche full-text dans le contenu
7. **Utilisateurs** — Liste et infos de profil

## 🔐 Authentification
- **Application Passwords** (WordPress auto-hébergé)
- **Jetpack REST API** (WordPress.com)
- Stockage sécurisé des credentials dans config.json

## ⚙️ Config requise

```json
{
  "wordpress": {
    "url": "https://example.com",
    "username": "admin",
    "app_password": "xxxx xxxx xxxx xxxx",
    "timeout": 30
  }
}
```

## 📋 Contraintes
- **Langue :** Français (SKILL.md en FR)
- **Pas de dépendances lourdes** (curl + jq suffisent)
- **Compatible macOS ARM64**
- **Logs** dans `~/.openclaw/workspace/.wordpress.log`
- **Gestion d'erreurs** propre (timeout, 401, 403, 404, 500)

## 📄 Format SKILL.md
Format standard OpenClaw AgentSkill avec :
- Description claire
- Prérequis (curl, jq, WordPress REST API activée)
- Commandes disponibles avec exemples
- Gestion des erreurs

## 📅 Planning (3 jours)

### Jour 1 — Auth + CLI de base
- [ ] `scripts/auth.sh` — Auth Application Passwords + Jetpack
- [ ] `scripts/wp-cli.sh` — Requêtes GET basiques (posts, pages, users)
- [ ] Gestion erreurs (timeout, codes HTTP)
- [ ] Logs dans `.wordpress.log`
- [ ] Tests sur WordPress auto-hébergé

### Jour 2 — CRUD complet
- [ ] Posts : créer, modifier, supprimer, brouillons, publication programmée
- [ ] Pages : CRUD complet
- [ ] Médias : upload, attachement featured image
- [ ] Commentaires : liste, approuver, rejeter, répondre, supprimer
- [ ] Catégories & Tags : créer, lister, associer
- [ ] Recherche full-text
- [ ] Utilisateurs : liste et profil

### Jour 3 — Skill packaging
- [ ] Rédiger `SKILL.md` complet (FR, format AgentSkill)
- [ ] `references/endpoints.md` (docs endpoints WP REST API v2)
- [ ] Tests bout en bout
- [ ] Publier sur ClawHub (`clawhub publish`)
- [ ] Push sur GitHub

## 🚀 Publication
```bash
clawhub publish ./wordpress
# ou GitHub
gh repo create openclaw-skill-wordpress --public
```

## 🤖 Intégration agent custom (usage futur)
```
Agent "Journaliste"
├── Skill: wordpress (publier articles)
├── Skill: web_search (surveiller actu)
├── Skill: xurl (partager sur réseaux)
└── Cron/Heartbeat (check périodique)
```

---

_Spécifications mises à jour le 2026-04-14_
