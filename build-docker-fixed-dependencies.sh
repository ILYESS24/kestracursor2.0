#!/bin/bash

# Build script that fixes dependency issues by ensuring proper module build order
set -e

echo "🔨 Building ALL AI for Docker (fixed dependencies method)..."

# Ensure the build directory exists
mkdir -p build/railway

# Set environment variables for build
export GRADLE_OPTS="-Xmx2g -XX:MaxMetaspaceSize=512m -Dorg.gradle.daemon=false"
export JAVA_OPTS="-Xmx2g -XX:MaxMetaspaceSize=512m"

# Initialize Git if needed (for Vite build)
if [ ! -d ".git" ]; then
    echo "Initializing Git repository for build..."
    git init
    git config user.email "build@allai.io"
    git config user.name "ALL AI Build"
    git config --global init.defaultBranch main
    git add .
    git commit -m "Initial commit for ALL AI build" || echo "Git commit failed, continuing..."
fi

# Build the application with proper module dependencies
chmod +x ./gradlew
echo "Starting Gradle build with fixed dependencies..."

# First, build the core modules in the correct order
echo "Building core modules..."
./gradlew :core:build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel \
    --stacktrace \
    --init-script build-docker.gradle

echo "Building tests module..."
./gradlew :tests:build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel \
    --stacktrace \
    --init-script build-docker.gradle

echo "Building storage-local module..."
./gradlew :storage-local:build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel \
    --stacktrace \
    --init-script build-docker.gradle

echo "Building CLI module..."
./gradlew :cli:build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel \
    --stacktrace \
    --init-script build-docker.gradle

# Now build the full application
echo "Building full application..."
./gradlew clean build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel \
    --stacktrace \
    --init-script build-docker.gradle

# Find the JAR file
JAR_PATH=""
if [ -f "build/libs/allai.jar" ]; then
    JAR_PATH="build/libs/allai.jar"
elif [ -f "cli/build/libs/allai.jar" ]; then
    JAR_PATH="cli/build/libs/allai.jar"
else
    # Find any JAR file with allai in the name
    JAR_PATH=$(find . -name "*allai*.jar" -type f | head -1)
fi

if [ -z "$JAR_PATH" ] || [ ! -f "$JAR_PATH" ]; then
    echo "❌ Error: JAR file not found"
    echo "Searching for JAR files..."
    find . -name "*.jar" -type f | head -10
    exit 1
fi

# Copy JAR to railway directory
cp "$JAR_PATH" build/railway/allai.jar

echo "✅ JAR file created successfully: build/railway/allai.jar"
echo "Source JAR: $JAR_PATH"
ls -la build/railway/allai.jar

echo "✅ Build completed successfully!"
