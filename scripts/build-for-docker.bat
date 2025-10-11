@echo off
REM Build script for ALL AI Docker images (Windows)
REM This script ensures the JAR is built and named correctly

echo 🔨 Building ALL AI for Docker...

REM Build the application
echo 🏗️  Building application...
gradlew.bat clean build --no-daemon

REM Build for Railway (creates build/railway/allai.jar)
echo 🚀 Building for Railway...
gradlew.bat buildForRailway --no-daemon

REM Verify the JAR files exist
if not exist "build\libs\allai-*.jar" (
    echo ❌ Main JAR not found in build/libs/
    exit /b 1
)

if not exist "build\railway\allai.jar" (
    echo ❌ Railway JAR not found in build/railway/
    exit /b 1
)

echo ✅ Build completed successfully!
echo 📁 JAR files created:
dir build\libs\allai-*.jar
dir build\railway\allai.jar

echo.
echo 🐳 Ready for Docker build!

pause
