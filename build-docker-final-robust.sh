#!/bin/bash

# Final robust build script for Docker - handles all edge cases
set -e

echo "🔨 Building ALL AI for Docker (final robust method)..."

# Backup original build.gradle
cp build.gradle build.gradle.backup

# Remove the Git properties plugin from build.gradle more carefully
sed -i '/id "com.gorylenko.gradle-git-properties" version "2.5.3"/d' build.gradle
sed -i '/apply plugin: "com.gorylenko.gradle-git-properties"/d' build.gradle

# Initialize Git repository if not already initialized
if [ ! -d ".git" ]; then
    echo "Initializing Git repository for build..."
    git init
    git config user.email "build@allai.io"
    git config user.name "ALL AI Build"
    git config --global init.defaultBranch main
    git add .
    git commit -m "Initial commit for ALL AI build" || echo "Git commit failed, continuing..."
else
    echo "Git repository already exists, skipping initialization"
fi

# Ensure the build directory exists
mkdir -p build/railway

# Set environment variables for robust build
export GRADLE_OPTS="-Xmx2g -XX:MaxMetaspaceSize=512m -Dorg.gradle.daemon=false"
export JAVA_OPTS="-Xmx2g -XX:MaxMetaspaceSize=512m"

# Build the application with robust options
chmod +x ./gradlew
echo "Starting Gradle build..."
./gradlew clean build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel \
    --stacktrace

# Check for JAR files in different possible locations
JAR_FOUND=false
JAR_PATH=""

if [ -f "build/libs/allai.jar" ]; then
    JAR_PATH="build/libs/allai.jar"
    JAR_FOUND=true
elif [ -f "build/libs/allai-*.jar" ]; then
    JAR_PATH=$(ls build/libs/allai-*.jar | head -1)
    JAR_FOUND=true
elif [ -f "cli/build/libs/allai.jar" ]; then
    JAR_PATH="cli/build/libs/allai.jar"
    JAR_FOUND=true
elif [ -f "cli/build/libs/allai-*.jar" ]; then
    JAR_PATH=$(ls cli/build/libs/allai-*.jar | head -1)
    JAR_FOUND=true
fi

if [ "$JAR_FOUND" = false ]; then
    echo "❌ Error: JAR file not found in expected locations"
    echo "Searching for JAR files..."
    find . -name "*.jar" -type f | head -10
    echo "Available files in build/libs/:"
    ls -la build/libs/ || echo "Directory does not exist"
    echo "Available files in cli/build/libs/:"
    ls -la cli/build/libs/ || echo "Directory does not exist"
    exit 1
fi

# Create railway directory and copy JAR
mkdir -p build/railway
cp "$JAR_PATH" build/railway/allai.jar

echo "✅ JAR file created successfully: build/railway/allai.jar"
echo "Source JAR: $JAR_PATH"
ls -la build/railway/allai.jar

# Restore original build.gradle
mv build.gradle.backup build.gradle

echo "✅ Build completed successfully!"
