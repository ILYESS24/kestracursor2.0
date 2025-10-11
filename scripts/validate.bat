@echo off
REM ALL AI Validation Script for Windows
REM This script validates the codebase before deployment

echo 🔍 Starting ALL AI validation...

REM Check if we're in the right directory
if not exist "build.gradle" (
    echo ❌ Not in the ALL AI project root directory
    exit /b 1
)

echo ✅ Validating project structure...

REM Check for required files
set required_files=README.md build.gradle settings.gradle Dockerfile Dockerfile.railway railway.json railway.toml ui\package.json ui\index.html

for %%f in (%required_files%) do (
    if not exist "%%f" (
        echo ❌ Missing required file: %%f
        exit /b 1
    )
)

echo ✅ All required files present

REM Validate JSON files
echo ✅ Validating JSON files...
python -c "import json; json.load(open('railway.json'))" 2>nul
if errorlevel 1 (
    echo ❌ Invalid railway.json
    exit /b 1
)

REM Check for remaining Kestra references
echo ✅ Checking for remaining Kestra references...

REM Check package.json
findstr /i "kestra" ui\package.json >nul
if not errorlevel 1 (
    echo ❌ Found Kestra references in package.json
    exit /b 1
)

REM Check index.html
findstr /i "kestra" ui\index.html >nul
if not errorlevel 1 (
    echo ❌ Found Kestra references in index.html
    exit /b 1
)

REM Check for hardcoded secrets
echo ✅ Checking for potential secrets...

REM Check for API keys
findstr /r "sk-[a-zA-Z0-9]" . >nul 2>nul
if not errorlevel 1 (
    echo ❌ Found potential OpenAI API key
    exit /b 1
)

REM Validate Gradle build
echo ✅ Validating Gradle configuration...
gradlew.bat tasks --no-daemon >nul 2>&1
if errorlevel 1 (
    echo ❌ Gradle configuration is invalid
    exit /b 1
)

echo ✅ Validation completed successfully!
echo.
echo 🚀 ALL AI is ready for deployment!
echo.
echo Next steps:
echo 1. Commit your changes: git add . ^&^& git commit -m "Your message"
echo 2. Push to GitHub: git push origin main
echo 3. The CI/CD pipeline will automatically run
echo 4. Check the Actions tab in GitHub for results

pause
