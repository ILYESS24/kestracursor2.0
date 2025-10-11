@echo off
REM Script de déploiement Railway pour ALL AI (Windows)
REM Usage: railway-deploy.bat

echo 🚀 Déploiement ALL AI sur Railway...

REM Vérifier que Railway CLI est installé
where railway >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Railway CLI n'est pas installé. Installation...
    npm install -g @railway/cli
)

REM Vérifier la connexion Railway
railway whoami >nul 2>nul
if %errorlevel% neq 0 (
    echo 🔐 Connexion à Railway...
    railway login
)

REM Build de l'application
echo 🔨 Build de l'application...
gradlew.bat clean buildForRailway

REM Vérifier que le JAR a été créé
if not exist "build\railway\allai.jar" (
    echo ❌ Erreur: allai.jar non trouvé dans build\railway\
    exit /b 1
)

echo ✅ Build terminé avec succès

REM Déploiement sur Railway
echo 🚀 Déploiement sur Railway...
railway up

echo ✅ Déploiement terminé!
echo 🌐 Votre application ALL AI est maintenant disponible sur Railway
echo 📊 Consultez les logs avec: railway logs
echo 🔧 Gérez votre projet avec: railway dashboard

pause
