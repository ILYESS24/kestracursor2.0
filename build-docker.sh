#!/bin/bash

# Build script for Docker that disables Git properties
set -e

echo "🔨 Building ALL AI for Docker (without Git properties)..."

# Set environment variables to disable Git properties
export GRADLE_OPTS="-DgitProperties.enabled=false -DgitProperties.dotGitDirectory=/dev/null"

# Build the application
chmod +x ./gradlew
./gradlew buildForRailway --no-daemon \
    -PgitProperties.enabled=false \
    -PgitProperties.dotGitDirectory=/dev/null \
    --gradle-user-home=/tmp/gradle-home

echo "✅ Build completed successfully!"
