#!/bin/bash

# Final build script for Docker that completely removes Git properties plugin
set -e

echo "🔨 Building ALL AI for Docker (final method - removing Git plugin)..."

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

# Build the application
chmod +x ./gradlew
./gradlew buildForRailway --no-daemon \
    --gradle-user-home=/tmp/gradle-home \
    --init-script build-docker.gradle \
    -x generateGitProperties

# Restore original build.gradle
mv build.gradle.backup build.gradle

echo "✅ Build completed successfully!"
