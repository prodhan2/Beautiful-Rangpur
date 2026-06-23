#!/bin/bash
# Google Play Store Release Build Script - Beautiful Rangpur

echo "🔨 Beautiful Rangpur - Google Play Store Release Build"
echo "==========================================="
echo ""

# Step 1: Clean
echo "Step 1: Cleaning builds..."
flutter clean
cd android && ./gradlew clean && cd ..

# Step 2: Get dependencies
echo "Step 2: Getting dependencies..."
flutter pub get

# Step 3: Build AAB (Recommended for Play Store)
echo "Step 3: Building App Bundle (AAB)..."
flutter build appbundle --release

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Build successful!"
    echo ""
    echo "📦 Release files:"
    echo "  AAB (for Play Store): build/app/outputs/bundle/release/app-release.aab"
    echo ""
    echo "🚀 Next steps:"
    echo "  1. Go to: https://play.google.com/console"
    echo "  2. Upload: build/app/outputs/bundle/release/app-release.aab"
    echo "  3. Fill required store listing details"
    echo "  4. Complete content rating questionnaire"
    echo "  5. Submit for review"
    echo ""
    echo "📋 For testing on device (alternative - builds APKs):"
    echo "  flutter build apk --split-per-abi --release"
    echo "  adb install build/app/outputs/apk/release/app-arm64-v8a-release.apk"
else
    echo "❌ Build failed!"
    exit 1
fi
