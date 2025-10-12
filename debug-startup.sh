#!/bin/bash

# Debug script for ALL AI startup issues
set -e

echo "🔍 Debugging ALL AI startup..."

# Check if JAR exists
if [ ! -f "/app/allai.jar" ]; then
    echo "❌ JAR file not found at /app/allai.jar"
    ls -la /app/
    exit 1
fi

echo "✅ JAR file found: /app/allai.jar"
ls -la /app/allai.jar

# Check Java version
echo "☕ Java version:"
java -version

# Check environment variables
echo "🌍 Environment variables:"
echo "PORT: ${PORT:-8080}"
echo "DATABASE_URL: ${DATABASE_URL:-not set}"
echo "RAILWAY_PUBLIC_DOMAIN: ${RAILWAY_PUBLIC_DOMAIN:-not set}"

# Check ALL_AI_CONFIGURATION
echo "⚙️ ALL_AI_CONFIGURATION:"
echo "${ALL_AI_CONFIGURATION:-not set}"

# Check if application.yml exists
if [ -f "/app/application.yml" ]; then
    echo "✅ application.yml found:"
    cat /app/application.yml
else
    echo "❌ application.yml not found"
fi

# Check data directory
echo "📁 Data directory:"
ls -la /app/data/ || echo "Data directory not accessible"

# Test JAR execution
echo "🚀 Testing JAR execution..."
java -jar /app/allai.jar --help || echo "JAR help command failed"

# Start with debug output
echo "🚀 Starting ALL AI with debug output..."
exec java -Xmx1g -XX:+UseG1GC -Djava.security.egd=file:/dev/./urandom \
    -Dmicronaut.config.files=application.yml \
    -Dlogging.level.io.kestra=DEBUG \
    -Dlogging.level.io.micronaut=DEBUG \
    -Dlogging.level.org.h2=DEBUG \
    -Dlogging.level.root=DEBUG \
    -jar /app/allai.jar server standalone
