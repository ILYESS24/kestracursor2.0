#!/bin/bash

# Simple build script for Docker that just removes Git plugin and builds
set -e

echo "🔨 Building ALL AI for Docker (simple method)..."

# Backup original build.gradle
cp build.gradle build.gradle.backup

# Remove the Git properties plugin from build.gradle
sed -i 's/id "com.gorylenko.gradle-git-properties" version "2.5.3"//' build.gradle

# Also remove any apply plugin lines for git properties
sed -i 's/apply plugin: "com.gorylenko.gradle-git-properties"//' build.gradle

# Create a minimal .git directory just in case
mkdir -p .git
echo "ref: refs/heads/main" > .git/HEAD
mkdir -p .git/refs/heads
echo "0000000000000000000000000000000000000000" > .git/refs/heads/main

# Build the application (no need to exclude generateGitProperties since plugin is removed)
chmod +x ./gradlew
./gradlew clean build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel \
    --stacktrace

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
    # Restore original build.gradle before exit
    mv build.gradle.backup build.gradle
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
