#!/bin/bash

# Script de déploiement Railway pour ALL AI
# Usage: ./railway-deploy.sh

set -e

echo "🚀 Déploiement ALL AI sur Railway..."

# Vérifier que Railway CLI est installé
if ! command -v railway &> /dev/null; then
    echo "❌ Railway CLI n'est pas installé. Installation..."
    npm install -g @railway/cli
fi

# Vérifier la connexion Railway
if ! railway whoami &> /dev/null; then
    echo "🔐 Connexion à Railway..."
    railway login
fi

# Build de l'application
echo "🔨 Build de l'application..."
./gradlew clean buildForRailway

# Vérifier que le JAR a été créé
if [ ! -f "build/railway/allai.jar" ]; then
    echo "❌ Erreur: allai.jar non trouvé dans build/railway/"
    exit 1
fi

echo "✅ Build terminé avec succès"

# Déploiement sur Railway
echo "🚀 Déploiement sur Railway..."
railway up

echo "✅ Déploiement terminé!"
echo "🌐 Votre application ALL AI est maintenant disponible sur Railway"
echo "📊 Consultez les logs avec: railway logs"
echo "🔧 Gérez votre projet avec: railway dashboard"
