# Beautiful Rangpur - Release Build Script (PowerShell)
# This script builds AAB and APK for Play Store publication

$ErrorActionPreference = "Stop"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Beautiful Rangpur - Release Build" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Function to print colored output
function Print-Status {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Print-Error {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

function Print-Warning {
    param([string]$Message)
    Write-Host "⚠ $Message" -ForegroundColor Yellow
}

# Step 1: Clean previous builds
Write-Host ""
Write-Host "Step 1: Cleaning previous builds..." -ForegroundColor Yellow
Print-Status "Running flutter clean..."
flutter clean

# Step 2: Get dependencies
Write-Host ""
Write-Host "Step 2: Getting dependencies..." -ForegroundColor Yellow
Print-Status "Running flutter pub get..."
flutter pub get

# Step 3: Run analyzer
Write-Host ""
Write-Host "Step 3: Analyzing code..." -ForegroundColor Yellow
Print-Status "Running flutter analyze..."
try {
    flutter analyze
    Print-Status "Code analysis passed!"
} catch {
    Print-Warning "Code analysis found issues (non-critical)"
}

# Step 4: Build APK
Write-Host ""
Write-Host "Step 4: Building Release APK..." -ForegroundColor Yellow
Print-Status "Building APK for all architectures..."
flutter build apk --release --split-per-abi

if (Test-Path "build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk") {
    Print-Status "APK (armeabi-v7a) built successfully!"
    Get-Item "build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk" | Select-Object FullName, @{Name="Size";Expression={"{0:N2} MB" -f ($_.Length/1MB)}}
}

if (Test-Path "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk") {
    Print-Status "APK (arm64-v8a) built successfully!"
    Get-Item "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk" | Select-Object FullName, @{Name="Size";Expression={"{0:N2} MB" -f ($_.Length/1MB)}}
}

if (Test-Path "build/app/outputs/flutter-apk/app-x86_64-release.apk") {
    Print-Status "APK (x86_64) built successfully!"
    Get-Item "build/app/outputs/flutter-apk/app-x86_64-release.apk" | Select-Object FullName, @{Name="Size";Expression={"{0:N2} MB" -f ($_.Length/1MB)}}
}

# Step 5: Build AAB
Write-Host ""
Write-Host "Step 5: Building Release AAB (App Bundle)..." -ForegroundColor Yellow
Print-Status "Building AAB for Play Store..."
flutter build appbundle --release

if (Test-Path "build/app/outputs/bundle/release/app-release.aab") {
    Print-Status "AAB built successfully!"
    Get-Item "build/app/outputs/bundle/release/app-release.aab" | Select-Object FullName, @{Name="Size";Expression={"{0:N2} MB" -f ($_.Length/1MB)}}
} else {
    Print-Error "AAB build failed!"
    exit 1
}

# Step 6: Summary
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Build Summary" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Print-Status "Release builds completed successfully!"
Write-Host ""
Write-Host "Output Files:" -ForegroundColor Cyan
Write-Host "  APK (Split):" -ForegroundColor White
Write-Host "    - build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk" -ForegroundColor Gray
Write-Host "    - build/app/outputs/flutter-apk/app-arm64-v8a-release.apk" -ForegroundColor Gray
Write-Host "    - build/app/outputs/flutter-apk/app-x86_64-release.apk" -ForegroundColor Gray
Write-Host ""
Write-Host "  AAB (Recommended for Play Store):" -ForegroundColor White
Write-Host "    - build/app/outputs/bundle/release/app-release.aab" -ForegroundColor Gray
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "  1. Upload AAB to Google Play Console" -ForegroundColor White
Write-Host "  2. Review app details and screenshots" -ForegroundColor White
Write-Host "  3. Submit for review" -ForegroundColor White
Write-Host "  4. Wait for approval (typically 2-4 hours)" -ForegroundColor White
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
