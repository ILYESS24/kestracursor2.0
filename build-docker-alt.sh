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
./gradlew buildForRailway --no-daemon \
    -PgitProperties.enabled=false \
    -PgitProperties.generateGitPropertiesFile=false \
    -PgitProperties.failOnNoGitDirectory=false \
    -PgitProperties.dotGitDirectory=.git \
    --gradle-user-home=/tmp/gradle-home

echo "✅ Build completed successfully!"
