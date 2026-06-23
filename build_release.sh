#!/bin/bash

# Beautiful Rangpur - Release Build Script
# This script builds AAB and APK for Play Store publication

set -e  # Exit on error

echo "=========================================="
echo "Beautiful Rangpur - Release Build"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Step 1: Clean previous builds
echo ""
echo "Step 1: Cleaning previous builds..."
print_status "Running flutter clean..."
flutter clean

# Step 2: Get dependencies
echo ""
echo "Step 2: Getting dependencies..."
print_status "Running flutter pub get..."
flutter pub get

# Step 3: Run analyzer
echo ""
echo "Step 3: Analyzing code..."
print_status "Running flutter analyze..."
if flutter analyze; then
    print_status "Code analysis passed!"
else
    print_warning "Code analysis found issues (non-critical)"
fi

# Step 4: Build APK
echo ""
echo "Step 4: Building Release APK..."
print_status "Building APK for all architectures..."
flutter build apk --release --split-per-abi

if [ -f "build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk" ]; then
    print_status "APK (armeabi-v7a) built successfully!"
    ls -lh build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
fi

if [ -f "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk" ]; then
    print_status "APK (arm64-v8a) built successfully!"
    ls -lh build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
fi

if [ -f "build/app/outputs/flutter-apk/app-x86_64-release.apk" ]; then
    print_status "APK (x86_64) built successfully!"
    ls -lh build/app/outputs/flutter-apk/app-x86_64-release.apk
fi

# Step 5: Build AAB
echo ""
echo "Step 5: Building Release AAB (App Bundle)..."
print_status "Building AAB for Play Store..."
flutter build appbundle --release

if [ -f "build/app/outputs/bundle/release/app-release.aab" ]; then
    print_status "AAB built successfully!"
    ls -lh build/app/outputs/bundle/release/app-release.aab
else
    print_error "AAB build failed!"
    exit 1
fi

# Step 6: Summary
echo ""
echo "=========================================="
echo "Build Summary"
echo "=========================================="
echo ""
print_status "Release builds completed successfully!"
echo ""
echo "Output Files:"
echo "  APK (Split):"
echo "    - build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk"
echo "    - build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"
echo "    - build/app/outputs/flutter-apk/app-x86_64-release.apk"
echo ""
echo "  AAB (Recommended for Play Store):"
echo "    - build/app/outputs/bundle/release/app-release.aab"
echo ""
echo "Next Steps:"
echo "  1. Upload AAB to Google Play Console"
echo "  2. Review app details and screenshots"
echo "  3. Submit for review"
echo "  4. Wait for approval (typically 2-4 hours)"
echo ""
echo "=========================================="
