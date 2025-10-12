#!/bin/bash

# Final robust build script for Docker - handles all edge cases
set -e

echo "🔨 Building ALL AI for Docker (final robust method)..."

# Backup original build.gradle
cp build.gradle build.gradle.backup

# Remove the Git properties plugin from build.gradle
sed -i 's/id "com.gorylenko.gradle-git-properties" version "2.5.3"//' build.gradle

# Also remove any apply plugin lines for git properties
sed -i 's/apply plugin: "com.gorylenko.gradle-git-properties"//' build.gradle

# Create a real Git repository with a commit for Vite
git init
git config user.email "build@allai.io"
git config user.name "ALL AI Build"
git config --global init.defaultBranch main
git add .
git commit -m "Initial commit for ALL AI build" || true

# Ensure the build directory exists
mkdir -p build/railway

# Set environment variables for robust build
export GRADLE_OPTS="-Xmx2g -XX:MaxMetaspaceSize=512m"
export JAVA_OPTS="-Xmx2g -XX:MaxMetaspaceSize=512m"

# Build the application with robust options
chmod +x ./gradlew
./gradlew clean build --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --build-cache \
    --parallel

# Verify the JAR was created and copy it to railway directory
if [ ! -f "build/libs/allai.jar" ]; then
    echo "❌ Error: JAR file not found at build/libs/allai.jar"
    echo "Available files in build/libs/:"
    ls -la build/libs/ || echo "Directory does not exist"
    exit 1
fi

# Create railway directory and copy JAR
mkdir -p build/railway
cp build/libs/allai.jar build/railway/allai.jar

echo "✅ JAR file created successfully: build/railway/allai.jar"
ls -la build/railway/allai.jar

# Restore original build.gradle
mv build.gradle.backup build.gradle

echo "✅ Build completed successfully!"
