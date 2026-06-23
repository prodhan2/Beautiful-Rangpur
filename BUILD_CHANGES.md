# Build Changes

## 2026-05-07

- Updated Android `compileSdk` from 35 to 36 in `android/app/build.gradle.kts` because current Android plugins require SDK 36.
- Kept Android `targetSdk` at 35 to avoid changing Play Store target behavior beyond the requested release build fix.
- Cleared generated `build/.cxx` cache after Gradle reported a locked CMake temp directory during release bundle creation.
