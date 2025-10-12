#!/bin/bash

# Build script that skips test compilation to avoid dependency issues
set -e

echo "🔨 Building ALL AI for Docker (skip tests method)..."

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

# Build the application without tests to avoid dependency issues
chmod +x ./gradlew
echo "Starting Gradle build without tests..."

# Build without tests to avoid the storage-local test dependency issue
./gradlew clean build -x test --no-daemon \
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
