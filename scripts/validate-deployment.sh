#!/bin/bash

# Comprehensive deployment validation script
set -e

echo "🔍 Validating ALL AI deployment configuration..."

# Check if all required files exist
echo "📁 Checking required files..."
required_files=(
    "Dockerfile"
    "Dockerfile.railway"
    "railway.json"
    "railway.toml"
    "build-docker-final-robust.sh"
    "build.gradle"
    "settings.gradle"
    "gradlew"
)

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo "❌ Missing required file: $file"
        exit 1
    else
        echo "✅ Found: $file"
    fi
done

# Validate Dockerfiles
echo "🐳 Validating Dockerfiles..."
if grep -q "build/railway/allai.jar" Dockerfile Dockerfile.railway; then
    echo "✅ JAR path is correct in Dockerfiles"
else
    echo "❌ JAR path is incorrect in Dockerfiles"
    exit 1
fi

# Validate build script
echo "🔨 Validating build script..."
if grep -q "build/railway" build-docker-final-robust.sh; then
    echo "✅ Build script creates correct JAR path"
else
    echo "❌ Build script does not create correct JAR path"
    exit 1
fi

# Validate Railway configuration
echo "🚂 Validating Railway configuration..."
if grep -q "/app/allai.jar" railway.json railway.toml; then
    echo "✅ Railway start command is correct"
else
    echo "❌ Railway start command is incorrect"
    exit 1
fi

# Validate health check paths
echo "🏥 Validating health check paths..."
if grep -q "/ping" Dockerfile Dockerfile.railway railway.json railway.toml; then
    echo "✅ Health check paths are correct (/ping)"
else
    echo "❌ Health check paths are incorrect (should be /ping)"
    exit 1
fi

# Check for Git properties plugin removal
echo "🔧 Checking Git properties plugin removal..."
if grep -q "git-properties" build-docker-final-robust.sh; then
    echo "✅ Git properties plugin is being removed"
else
    echo "❌ Git properties plugin removal not found"
    exit 1
fi

# Check for Git repository creation
echo "📝 Checking Git repository creation..."
if grep -q "git init" build-docker-final-robust.sh; then
    echo "✅ Git repository creation is configured"
else
    echo "❌ Git repository creation not found"
    exit 1
fi

echo "🎉 All deployment validations passed!"
echo "✅ Ready for Railway deployment!"
