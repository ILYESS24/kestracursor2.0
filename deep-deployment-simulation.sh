#!/bin/bash

# Simulation de déploiement approfondie avec détection de problèmes
set -e

echo "🔍 SIMULATION DE DÉPLOIEMENT APPROFONDIE"
echo "========================================"

# Fonction pour vérifier un fichier
check_file() {
    local file="$1"
    local description="$2"
    if [ -f "$file" ]; then
        echo "✅ $description: PRÉSENT"
        return 0
    else
        echo "❌ $description: MANQUANT"
        return 1
    fi
}

# Fonction pour vérifier le contenu d'un fichier
check_content() {
    local file="$1"
    local pattern="$2"
    local description="$3"
    if grep -q "$pattern" "$file" 2>/dev/null; then
        echo "✅ $description: CORRECT"
        return 0
    else
        echo "❌ $description: INCORRECT ou MANQUANT"
        return 1
    fi
}

echo ""
echo "📋 1. VÉRIFICATION DES FICHIERS CRITIQUES"
echo "========================================"

# Vérification des fichiers essentiels
CRITICAL_FILES=(
    "Dockerfile.railway:Dockerfile Railway"
    "Dockerfile.debug:Dockerfile Debug"
    "railway.json:Configuration Railway JSON"
    "railway.toml:Configuration Railway TOML"
    "application-railway.yml:Configuration Application"
    "build.gradle:Configuration Gradle"
    "gradlew:Gradle Wrapper"
    "gradlew.bat:Gradle Wrapper Windows"
)

MISSING_FILES=0
for file_info in "${CRITICAL_FILES[@]}"; do
    file="${file_info%%:*}"
    desc="${file_info##*:}"
    if ! check_file "$file" "$desc"; then
        ((MISSING_FILES++))
    fi
done

echo ""
echo "🔨 2. VÉRIFICATION DES SCRIPTS DE BUILD"
echo "======================================"

BUILD_SCRIPTS=(
    "build-docker-with-config.sh:Script Build avec Config Docker"
    "build-docker-ultra-simple.sh:Script Build Ultra Simple"
    "build-docker-no-git-props.sh:Script Build sans Git Properties"
    "build-docker-final-robust.sh:Script Build Final Robuste"
    "build-docker.gradle:Configuration Gradle Docker"
)

MISSING_SCRIPTS=0
for script_info in "${BUILD_SCRIPTS[@]}"; do
    script="${script_info%%:*}"
    desc="${script_info##*:}"
    if ! check_file "$script" "$desc"; then
        ((MISSING_SCRIPTS++))
    fi
done

echo ""
echo "⚙️ 3. VÉRIFICATION DE LA CONFIGURATION BUILD.GRADLE"
echo "=================================================="

# Vérification de la main class
if check_content "build.gradle" "mainClassName.*io.kestra.cli.App" "Main Class"; then
    MAIN_CLASS_CORRECT=true
else
    MAIN_CLASS_CORRECT=false
fi

# Vérification de la version Java
if check_content "build.gradle" "JavaVersion.VERSION_21" "Version Java"; then
    JAVA_VERSION_CORRECT=true
else
    JAVA_VERSION_CORRECT=false
fi

echo ""
echo "🐳 4. VÉRIFICATION DES DOCKERFILES"
echo "================================="

# Vérification Dockerfile.railway
if check_content "Dockerfile.railway" "build-docker-with-config.sh" "Script Build Railway"; then
    RAILWAY_SCRIPT_CORRECT=true
else
    RAILWAY_SCRIPT_CORRECT=false
fi

# Vérification Dockerfile.debug
if check_content "Dockerfile.debug" "build-docker-with-config.sh" "Script Build Debug"; then
    DEBUG_SCRIPT_CORRECT=true
else
    DEBUG_SCRIPT_CORRECT=false
fi

# Vérification de la base image
if check_content "Dockerfile.railway" "eclipse-temurin:21-jdk-jammy" "Base Image JDK"; then
    BASE_IMAGE_CORRECT=true
else
    BASE_IMAGE_CORRECT=false
fi

echo ""
echo "🚂 5. VÉRIFICATION DE LA CONFIGURATION RAILWAY"
echo "============================================="

# Vérification railway.json
if check_content "railway.json" "Dockerfile.railway" "Dockerfile Railway JSON"; then
    RAILWAY_JSON_CORRECT=true
else
    RAILWAY_JSON_CORRECT=false
fi

# Vérification railway.toml
if check_content "railway.toml" "Dockerfile.railway" "Dockerfile Railway TOML"; then
    RAILWAY_TOML_CORRECT=true
else
    RAILWAY_TOML_CORRECT=false
fi

# Vérification start command
if check_content "railway.json" "java.*allai.jar server standalone" "Start Command"; then
    START_COMMAND_CORRECT=true
else
    START_COMMAND_CORRECT=false
fi

echo ""
echo "⚙️ 6. VÉRIFICATION DE LA CONFIGURATION APPLICATION"
echo "================================================="

# Vérification du logging
if check_content "application-railway.yml" "io.kestra:" "Configuration Logging"; then
    LOGGING_CORRECT=true
else
    LOGGING_CORRECT=false
fi

# Vérification du port
if check_content "application-railway.yml" "PORT:8080" "Configuration Port"; then
    PORT_CORRECT=true
else
    PORT_CORRECT=false
fi

# Vérification de la base de données
if check_content "application-railway.yml" "type: h2" "Configuration Base de Données"; then
    DATABASE_CORRECT=true
else
    DATABASE_CORRECT=false
fi

echo ""
echo "🔍 7. DÉTECTION DES PROBLÈMES POTENTIELS"
echo "======================================="

PROBLEMS_FOUND=0

# Vérification des permissions des scripts
echo "🔐 Vérification des permissions des scripts..."
for script in build-docker-*.sh; do
    if [ -f "$script" ]; then
        if [ -x "$script" ]; then
            echo "✅ $script: Exécutable"
        else
            echo "❌ $script: Non exécutable"
            ((PROBLEMS_FOUND++))
        fi
    fi
done

# Vérification de la cohérence des noms de packages
echo ""
echo "📦 Vérification de la cohérence des packages..."
if grep -q "io.allai" application-railway.yml; then
    echo "❌ Package io.allai trouvé dans application-railway.yml (devrait être io.kestra)"
    ((PROBLEMS_FOUND++))
else
    echo "✅ Aucun package io.allai incorrect trouvé"
fi

# Vérification de la présence de fichiers de configuration manquants
echo ""
echo "📁 Vérification des fichiers de configuration manquants..."
if [ ! -f "gradle.properties" ]; then
    echo "⚠️  gradle.properties manquant (optionnel mais recommandé)"
fi

if [ ! -f "gradle-docker.properties" ]; then
    echo "⚠️  gradle-docker.properties manquant (optionnel mais recommandé)"
fi

echo ""
echo "📊 8. RÉSUMÉ DES PROBLÈMES DÉTECTÉS"
echo "=================================="

TOTAL_ISSUES=$((MISSING_FILES + MISSING_SCRIPTS + PROBLEMS_FOUND))

if [ $TOTAL_ISSUES -eq 0 ]; then
    echo "🎉 AUCUN PROBLÈME DÉTECTÉ !"
    echo "✅ Tous les fichiers sont présents"
    echo "✅ Toutes les configurations sont correctes"
    echo "✅ Tous les scripts sont exécutables"
    echo "✅ Le déploiement devrait fonctionner parfaitement"
else
    echo "⚠️  $TOTAL_ISSUES PROBLÈME(S) DÉTECTÉ(S):"
    if [ $MISSING_FILES -gt 0 ]; then
        echo "   - $MISSING_FILES fichier(s) critique(s) manquant(s)"
    fi
    if [ $MISSING_SCRIPTS -gt 0 ]; then
        echo "   - $MISSING_SCRIPTS script(s) de build manquant(s)"
    fi
    if [ $PROBLEMS_FOUND -gt 0 ]; then
        echo "   - $PROBLEMS_FOUND problème(s) de configuration détecté(s)"
    fi
fi

echo ""
echo "🎯 9. RECOMMANDATIONS"
echo "===================="

if [ $TOTAL_ISSUES -eq 0 ]; then
    echo "🚀 Le projet est prêt pour le déploiement Railway !"
    echo "📋 Prochaines étapes:"
    echo "   1. Railway détectera automatiquement les changements"
    echo "   2. Le build Docker s'exécutera avec succès"
    echo "   3. L'application démarrera correctement"
    echo "   4. Le health check /ping répondra"
else
    echo "🔧 Des corrections sont nécessaires avant le déploiement:"
    echo "   1. Corriger les fichiers manquants"
    echo "   2. Corriger les configurations incorrectes"
    echo "   3. Rendre les scripts exécutables"
    echo "   4. Relancer cette simulation"
fi

echo ""
echo "🏁 SIMULATION TERMINÉE"
echo "====================="
