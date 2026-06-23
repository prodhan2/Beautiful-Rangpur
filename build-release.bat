@echo off
REM Google Play Store Release Build Script - Beautiful Rangpur (Windows)

echo.
echo ===============================================
echo Beautiful Rangpur - Google Play Store Release
echo ===============================================
echo.

REM Step 1: Clean
echo Step 1: Cleaning builds...
call flutter clean
cd android
call gradlew clean
cd ..

REM Step 2: Get dependencies
echo Step 2: Getting dependencies...
call flutter pub get

REM Step 3: Build AAB (Recommended for Play Store)
echo.
echo Step 3: Building App Bundle (AAB) for Play Store...
echo.
call flutter build appbundle --release

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ===== BUILD SUCCESSFUL =====
    echo.
    echo Release AAB location:
    echo   build\app\outputs\bundle\release\app-release.aab
    echo.
    echo Next steps:
    echo   1. Open: https://play.google.com/console
    echo   2. Upload the AAB file
    echo   3. Fill in store listing details
    echo   4. Submit for review
    echo.
    echo For testing on Android device (alternative):
    echo   flutter build apk --split-per-abi --release
    echo   adb install build\app\outputs\apk\release\app-arm64-v8a-release.apk
    echo.
) else (
    echo.
    echo ===== BUILD FAILED =====
    echo Check the error messages above.
    echo.
    pause
    exit /b 1
)

pause
