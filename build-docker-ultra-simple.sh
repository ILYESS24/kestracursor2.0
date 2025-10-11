#!/bin/bash

# Ultra-simple build script for Docker - no init scripts, no exclusions
set -e

echo "🔨 Building ALL AI for Docker (ultra-simple method)..."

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

# Build the application with minimal options
chmod +x ./gradlew
./gradlew buildForRailway --no-daemon

# Restore original build.gradle
mv build.gradle.backup build.gradle

echo "✅ Build completed successfully!"
