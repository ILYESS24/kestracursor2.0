#!/bin/bash

# Build script for ALL AI Docker images
# This script ensures the JAR is built and named correctly

set -e

echo "🔨 Building ALL AI for Docker..."

# Make gradlew executable
chmod +x ./gradlew

# Clean previous builds
echo "🧹 Cleaning previous builds..."
./gradlew clean

# Build the application
echo "🏗️  Building application..."
./gradlew build --no-daemon

# Build for Railway (creates build/railway/allai.jar)
echo "🚀 Building for Railway..."
./gradlew buildForRailway --no-daemon

# Verify the JAR files exist
if [ ! -f "build/libs/allai-*.jar" ]; then
    echo "❌ Main JAR not found in build/libs/"
    exit 1
fi

if [ ! -f "build/railway/allai.jar" ]; then
    echo "❌ Railway JAR not found in build/railway/"
    exit 1
fi

echo "✅ Build completed successfully!"
echo "📁 JAR files created:"
ls -la build/libs/allai-*.jar
ls -la build/railway/allai.jar

echo ""
echo "🐳 Ready for Docker build!"
