#!/bin/bash

# Alternative build script for Docker that completely bypasses Git properties
set -e

echo "🔨 Building ALL AI for Docker (alternative method)..."

# Create a dummy .git directory with minimal structure
mkdir -p .git
echo "ref: refs/heads/main" > .git/HEAD
mkdir -p .git/refs/heads
echo "0000000000000000000000000000000000000000" > .git/refs/heads/main

# Set environment variables to completely disable Git properties
export GRADLE_OPTS="-DgitProperties.enabled=false -DgitProperties.generateGitPropertiesFile=false -DgitProperties.failOnNoGitDirectory=false"

# Build the application with explicit Git properties disable
chmod +x ./gradlew
./gradlew clean build --no-daemon \
    -PgitProperties.enabled=false \
    -PgitProperties.generateGitPropertiesFile=false \
    -PgitProperties.failOnNoGitDirectory=false \
    -PgitProperties.dotGitDirectory=.git \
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
    exit 1
fi

# Create railway directory and copy JAR
mkdir -p build/railway
cp "$JAR_PATH" build/railway/allai.jar

echo "✅ JAR file created successfully: build/railway/allai.jar"
echo "Source JAR: $JAR_PATH"
ls -la build/railway/allai.jar

echo "✅ Build completed successfully!"
