#!/bin/bash

# ALL AI Validation Script
# This script validates the codebase before deployment

set -e

echo "🔍 Starting ALL AI validation..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if we're in the right directory
if [ ! -f "build.gradle" ]; then
    print_error "Not in the ALL AI project root directory"
    exit 1
fi

print_status "Validating project structure..."

# Check for required files
required_files=(
    "README.md"
    "build.gradle"
    "settings.gradle"
    "Dockerfile"
    "Dockerfile.railway"
    "railway.json"
    "railway.toml"
    "ui/package.json"
    "ui/index.html"
)

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        print_error "Missing required file: $file"
        exit 1
    fi
done

print_status "All required files present"

# Validate YAML files
print_status "Validating YAML files..."
find . -name "*.yml" -o -name "*.yaml" | while read file; do
    if ! python3 -c "import yaml; yaml.safe_load(open('$file'))" 2>/dev/null; then
        print_error "Invalid YAML file: $file"
        exit 1
    fi
done

# Validate JSON files
print_status "Validating JSON files..."
if ! python3 -c "import json; json.load(open('railway.json'))" 2>/dev/null; then
    print_error "Invalid railway.json"
    exit 1
fi

# Validate TOML files
print_status "Validating TOML files..."
if ! python3 -c "import toml; toml.load('railway.toml')" 2>/dev/null; then
    print_error "Invalid railway.toml"
    exit 1
fi

# Check for remaining Kestra references
print_status "Checking for remaining Kestra references..."

# Check README.md
if grep -i "kestra" README.md | grep -v "ALL AI" | grep -v "allai" | grep -v "kestracursor"; then
    print_warning "Found potential Kestra references in README.md"
    grep -i "kestra" README.md | grep -v "ALL AI" | grep -v "allai" | grep -v "kestracursor"
fi

# Check package.json
if grep -i "kestra" ui/package.json; then
    print_error "Found Kestra references in package.json"
    exit 1
fi

# Check index.html
if grep -i "kestra" ui/index.html; then
    print_error "Found Kestra references in index.html"
    exit 1
fi

# Check for hardcoded secrets
print_status "Checking for potential secrets..."

if grep -r "sk-[a-zA-Z0-9]" . --exclude-dir=.git --exclude-dir=node_modules 2>/dev/null; then
    print_error "Found potential OpenAI API key"
    exit 1
fi

if grep -r "password.*=.*['\"][^'\"]{8,}['\"]" . --exclude-dir=.git --exclude-dir=node_modules 2>/dev/null; then
    print_error "Found potential hardcoded password"
    exit 1
fi

# Validate Gradle build
print_status "Validating Gradle configuration..."
if ! ./gradlew tasks --no-daemon >/dev/null 2>&1; then
    print_error "Gradle configuration is invalid"
    exit 1
fi

# Validate Docker files
print_status "Validating Docker files..."
if ! docker run --rm -i hadolint/hadolint < Dockerfile >/dev/null 2>&1; then
    print_warning "Dockerfile has linting issues"
fi

if ! docker run --rm -i hadolint/hadolint < Dockerfile.railway >/dev/null 2>&1; then
    print_warning "Dockerfile.railway has linting issues"
fi

# Check if gradlew is executable
if [ ! -x "./gradlew" ]; then
    print_warning "gradlew is not executable, fixing..."
    chmod +x ./gradlew
fi

# Run tests if requested
if [ "$1" = "--test" ]; then
    print_status "Running tests..."
    ./gradlew test --no-daemon
    print_status "Tests passed"
fi

# Build application if requested
if [ "$1" = "--build" ] || [ "$2" = "--build" ]; then
    print_status "Building application..."
    ./gradlew build --no-daemon
    print_status "Build successful"
fi

print_status "Validation completed successfully!"
echo ""
echo "🚀 ALL AI is ready for deployment!"
echo ""
echo "Next steps:"
echo "1. Commit your changes: git add . && git commit -m 'Your message'"
echo "2. Push to GitHub: git push origin main"
echo "3. The CI/CD pipeline will automatically run"
echo "4. Check the Actions tab in GitHub for results"
