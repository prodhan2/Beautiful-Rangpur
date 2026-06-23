@echo off
REM Google Play Store Release Build Script - Beautiful Rangpur
REM Windows Batch Script for building AAB and Split APKs

echo.
echo ===============================================
echo Beautiful Rangpur - Google Play Store Release
echo ===============================================
echo.

REM Check if Flutter is installed
flutter --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Flutter is not installed or not in PATH
    echo Please install Flutter from https://flutter.dev
    pause
    exit /b 1
)

REM Step 1: Clean
echo Step 1: Cleaning builds...
call flutter clean
cd android
call gradlew clean
cd ..

REM Step 2: Get dependencies
echo Step 2: Getting dependencies...
call flutter pub get

echo.
echo ===== Build Options =====
echo 1. Build AAB only (recommended for Play Store)
echo 2. Build Split APKs only (for testing)
echo 3. Build both AAB and Split APKs
echo 4. Cancel
echo.

set /p choice="Enter your choice (1-4): "

if "%choice%"=="1" goto build_aab
if "%choice%"=="2" goto build_apk
if "%choice%"=="3" goto build_both
if "%choice%"=="4" goto cancel

echo Invalid choice. Please try again.
goto :eof

:build_aab
echo.
echo Step 3: Building App Bundle (AAB) for Play Store...
echo.
call flutter build appbundle --release
goto check_aab

:build_apk
echo.
echo Step 3: Building Split APKs for testing...
echo.
call flutter build apk --split-per-abi --release
goto check_apk

:build_both
echo.
echo Step 3a: Building App Bundle (AAB) for Play Store...
echo.
call flutter build appbundle --release
if %ERRORLEVEL% NEQ 0 (
    echo AAB build failed!
    pause
    exit /b 1
)
echo AAB build successful!

echo.
echo Step 3b: Building Split APKs for testing...
echo.
call flutter build apk --split-per-abi --release
goto check_both

:check_aab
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
) else (
    echo.
    echo ===== BUILD FAILED =====
    echo Check the error messages above.
)
pause
exit /b %ERRORLEVEL%

:check_apk
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ===== BUILD SUCCESSFUL =====
    echo.
    echo Release APKs location:
    echo   build\app\outputs\apk\release\app-arm64-v8a-release.apk
    echo   build\app\outputs\apk\release\app-armeabi-v7a-release.apk
    echo   build\app\outputs\apk\release\app-x86_64-release.apk
    echo.
    echo To install on device:
    echo   adb install build\app\outputs\apk\release\app-arm64-v8a-release.apk
    echo.
) else (
    echo.
    echo ===== BUILD FAILED =====
    echo Check the error messages above.
)
pause
exit /b %ERRORLEVEL%

:check_both
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ===== BUILD SUCCESSFUL =====
    echo.
    echo Release AAB location:
    echo   build\app\outputs\bundle\release\app-release.aab
    echo.
    echo Release APKs location:
    echo   build\app\outputs\apk\release\app-arm64-v8a-release.apk
    echo   build\app\outputs\apk\release\app-armeabi-v7a-release.apk
    echo   build\app\outputs\apk\release\app-x86_64-release.apk
    echo.
    echo Next steps for Play Store:
    echo   1. Upload AAB to https://play.google.com/console
    echo   2. For testing: adb install build\app\outputs\apk\release\app-arm64-v8a-release.apk
    echo.
) else (
    echo.
    echo ===== BUILD FAILED =====
    echo Check the error messages above.
)
pause
exit /b %ERRORLEVEL%

:cancel
echo Build cancelled.
pause
exit /b 0
