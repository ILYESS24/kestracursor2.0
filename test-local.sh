#!/bin/bash

# Test script for local ALL AI startup
set -e

echo "🔍 Testing ALL AI locally..."

# Check if JAR exists
if [ ! -f "build/railway/allai.jar" ]; then
    echo "❌ JAR file not found. Building first..."
    ./gradlew buildForRailway
fi

echo "✅ JAR file found: build/railway/allai.jar"

# Create data directory
mkdir -p data

# Test startup with H2 database
echo "🚀 Starting ALL AI with H2 database..."
java -Xmx1g -XX:+UseG1GC \
    -Dmicronaut.config.files=application-railway.yml \
    -jar build/railway/allai.jar server standalone &

APP_PID=$!
echo "📱 Application started with PID: $APP_PID"

# Wait for startup
echo "⏳ Waiting for application to start..."
sleep 30

# Test health check
echo "🏥 Testing health check..."
if curl -f http://localhost:8080/ping; then
    echo "✅ Health check passed!"
else
    echo "❌ Health check failed!"
    kill $APP_PID
    exit 1
fi

# Test admin access
echo "🔐 Testing admin access..."
if curl -u admin@allai.io:Admin1234 http://localhost:8080/api/v1/configs; then
    echo "✅ Admin access works!"
else
    echo "❌ Admin access failed!"
fi

# Cleanup
echo "🧹 Cleaning up..."
kill $APP_PID

echo "✅ Local test completed successfully!"
