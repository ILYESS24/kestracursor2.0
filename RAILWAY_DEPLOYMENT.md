# 🚀 Déploiement ALL AI sur Railway

Ce guide vous explique comment déployer ALL AI sur Railway, une plateforme de déploiement cloud moderne.

## 📋 Prérequis

- Compte Railway (gratuit sur [railway.app](https://railway.app))
- Repository GitHub avec le code ALL AI
- Compte GitHub connecté à Railway

## 🛠️ Configuration Railway

### 1. Créer un nouveau projet Railway

1. Connectez-vous à [Railway](https://railway.app)
2. Cliquez sur "New Project"
3. Sélectionnez "Deploy from GitHub repo"
4. Choisissez votre repository ALL AI

### 2. Ajouter une base de données PostgreSQL

1. Dans votre projet Railway, cliquez sur "New"
2. Sélectionnez "Database" → "PostgreSQL"
3. Railway créera automatiquement une base de données et fournira `DATABASE_URL`

### 3. Configurer les variables d'environnement

Dans les paramètres de votre service ALL AI, ajoutez ces variables :

```bash
# Configuration ALL AI (copiez depuis railway.env.example)
ALL_AI_CONFIGURATION=allai:
  server:
    port: ${PORT}
    host: 0.0.0.0
  repository:
    type: postgres
  storage:
    type: local
    local:
      basePath: "/app/storage"
  queue:
    type: postgres
  tasks:
    tmpDir:
      path: /tmp/allai-wd/tmp
  url: https://${RAILWAY_PUBLIC_DOMAIN}/

datasources:
  postgres:
    url: ${DATABASE_URL}
    driverClassName: org.postgresql.Driver

flyway:
  datasources:
    postgres:
      enabled: true
      locations:
        - classpath:migrations/postgres
      ignore-migration-patterns: "*:missing,*:future"
      out-of-order: true
```

### 4. Variables optionnelles

```bash
# Plugins (optionnel)
ALL_AI_PLUGINS=io.kestra.plugin.aws,io.kestra.plugin.gcp

# Python libraries (optionnel)
PYTHON_LIBRARIES=pandas,numpy,requests

# Authentification basique (recommandé)
ALL_AI_BASIC_AUTH_USERNAME=admin
ALL_AI_BASIC_AUTH_PASSWORD=votre-mot-de-passe-securise

# Monitoring
ALL_AI_METRICS_ENABLED=true
ALL_AI_LOGGING_LEVEL=INFO
```

## 🚀 Déploiement

### Méthode 1 : Déploiement automatique

1. Railway détectera automatiquement le `Dockerfile.railway`
2. Le build se lancera automatiquement
3. Votre application sera disponible sur l'URL fournie par Railway

### Méthode 2 : Déploiement manuel

```bash
# Installer Railway CLI
npm install -g @railway/cli

# Se connecter
railway login

# Lier le projet
railway link

# Déployer
railway up
```

## 🔧 Configuration avancée

### Build optimisé

Le `Dockerfile.railway` est optimisé pour Railway avec :
- Image Java 21 JRE
- Utilisateur non-root pour la sécurité
- Health checks intégrés
- Configuration automatique du port

### Base de données

Railway fournit automatiquement :
- `DATABASE_URL` : URL de connexion PostgreSQL
- Migration automatique avec Flyway
- Sauvegarde automatique

### Monitoring

Railway fournit :
- Logs en temps réel
- Métriques de performance
- Alertes automatiques
- Redémarrage automatique en cas d'échec

## 🌐 Accès à l'application

Une fois déployé :
1. Railway vous fournira une URL publique (ex: `https://allai-production.up.railway.app`)
2. Accédez à l'interface web ALL AI
3. Connectez-vous avec les identifiants configurés

## 🔒 Sécurité

### Authentification recommandée

```bash
ALL_AI_BASIC_AUTH_USERNAME=admin
ALL_AI_BASIC_AUTH_PASSWORD=un-mot-de-passe-tres-securise
```

### Variables sensibles

- Stockez les secrets dans Railway Variables
- N'utilisez jamais de mots de passe en dur
- Activez l'authentification basique

## 📊 Monitoring et logs

### Logs Railway

```bash
# Voir les logs en temps réel
railway logs

# Voir les logs d'un service spécifique
railway logs --service allai
```

### Métriques

Railway fournit automatiquement :
- CPU et mémoire
- Requêtes HTTP
- Temps de réponse
- Erreurs

## 🚨 Dépannage

### Problèmes courants

1. **Port non configuré** : Vérifiez que `PORT` est utilisé dans la configuration
2. **Base de données** : Vérifiez que `DATABASE_URL` est correct
3. **Mémoire insuffisante** : Railway limite à 1GB par défaut

### Logs utiles

```bash
# Voir les logs de build
railway logs --build

# Voir les logs d'exécution
railway logs --deploy
```

## 💰 Coûts

- **Plan gratuit** : 500 heures/mois, 1GB RAM
- **Plan Pro** : $5/mois, 8GB RAM, déploiements illimités
- **Base de données** : Incluse dans les plans

## 🔄 Mise à jour

Pour mettre à jour votre déploiement :
1. Poussez vos changements sur GitHub
2. Railway redéploiera automatiquement
3. Ou utilisez `railway up` pour forcer un redéploiement

## 📞 Support

- [Documentation Railway](https://docs.railway.app)
- [Support Railway](https://railway.app/support)
- [Communauté ALL AI](https://allai.io/slack)

---

🎉 **Félicitations !** Votre instance ALL AI est maintenant déployée sur Railway et accessible depuis n'importe où sur Internet !
