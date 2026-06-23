# Gradle Build Error Fix - Tasks

## Overview

This bugfix spec addresses invalid Gradle API calls in `android/app/build.gradle.kts` that prevent release builds from completing. The tasks follow a structured approach: first confirming the bug exists through exploration tests, then implementing the fix, verifying preservation of existing behavior, and running integration tests.

## Task 1: Write Bug Condition Exploration Property Test

**Status**: [ ] Not Started

**Objective**: Write a property-based test that confirms the bug exists on unfixed code by attempting to build the release APK/AAB and capturing the Gradle compilation errors.

**Acceptance Criteria**:
- [ ] Test attempts to execute `flutter build appbundle --release` on unfixed code
- [ ] Test captures and validates that Gradle compilation errors occur
- [ ] Test confirms "Unresolved reference: `doNotTrackState`" error is present
- [ ] Test confirms "Unresolved reference: `LintAnalysisTask`" error is present (if applicable)
- [ ] Test documents the exact error messages and stack traces
- [ ] Test fails on unfixed code (demonstrating the bug exists)
- [ ] Test is written as a property-based test using the project's testing framework

**Sub-tasks**:

### 1.1 Set up test infrastructure for Gradle build testing

**Acceptance Criteria**:
- [ ] Identify the project's testing framework (likely Kotlin/Gradle test framework)
- [ ] Create test file at `android/app/build.gradle.kts.test.kt` or appropriate location
- [ ] Set up test utilities for executing Gradle builds and capturing output
- [ ] Verify test infrastructure can execute shell commands and capture stderr/stdout

### 1.2 Write property test for bug condition detection

**Acceptance Criteria**:
- [ ] Property test generates multiple build scenarios (release builds with different configurations)
- [ ] For each scenario, test executes `flutter build appbundle --release`
- [ ] Test captures build output and error messages
- [ ] Test validates that compilation errors contain "doNotTrackState" or "LintAnalysisTask" references
- [ ] Test documents counterexamples showing the exact errors encountered
- [ ] Test is annotated with: **Validates: Requirements 1.1, 1.2, 1.3**

### 1.3 Run exploration test and document findings

**Acceptance Criteria**:
- [ ] Execute the exploration test on unfixed code
- [ ] Test fails as expected (confirming bug exists)
- [ ] Document the failing examples and error messages
- [ ] Verify that the errors match the expected bug condition from requirements
- [ ] Record the exact Gradle error output for reference during fix implementation

---

## Task 2: Implement the Fix Using Valid Gradle API

**Status**: [ ] Not Started

**Objective**: Replace invalid `doNotTrackState()` calls with valid Gradle API methods to disable state tracking without compilation errors.

**Acceptance Criteria**:
- [ ] All `doNotTrackState()` method calls are replaced with valid Gradle API
- [ ] Unresolved references to `LintAnalysisTask` are resolved or removed
- [ ] Safe navigation operators (`?.`) are used for task access
- [ ] Build script compiles without errors
- [ ] Release build completes successfully: `flutter build appbundle --release`
- [ ] No new compilation errors are introduced
- [ ] The fix maintains the original intent of disabling state tracking

**Sub-tasks**:

### 2.1 Analyze current build.gradle.kts and identify all invalid API calls

**Acceptance Criteria**:
- [ ] Read `android/app/build.gradle.kts` and locate the `afterEvaluate` block
- [ ] Identify all `doNotTrackState()` calls and their context
- [ ] Identify all references to `LintAnalysisTask` or other unresolved types
- [ ] Document the tasks being configured (e.g., `copyFlutterAssetsRelease`, `lintVitalAnalyzeRelease`)
- [ ] Verify which tasks actually exist in the build configuration
- [ ] Create a mapping of invalid calls to their intended purpose

### 2.2 Replace invalid method calls with valid Gradle API

**Acceptance Criteria**:
- [ ] Replace `doNotTrackState(String)` calls with `notTracked()` method
- [ ] If `notTracked()` is not available, use `outputs.doNotCacheIf { true }` instead
- [ ] Ensure all task references use safe navigation: `tasks.findByName("taskName")?.notTracked()`
- [ ] Remove or properly resolve any `LintAnalysisTask` references
- [ ] Maintain the same task configuration logic and intent
- [ ] Add comments explaining the state tracking configuration

### 2.3 Verify build script compiles and release build succeeds

**Acceptance Criteria**:
- [ ] Run `./gradlew build` in the android directory to verify compilation
- [ ] Run `flutter build appbundle --release` to verify release build completes
- [ ] Verify no Gradle compilation errors occur
- [ ] Verify the APK/AAB is generated successfully
- [ ] Verify build output contains no warnings related to the fixed code
- [ ] Document the successful build output

---

## Task 3: Write Preservation Property Tests

**Status**: [ ] Not Started

**Objective**: Write property-based tests to verify that debug builds, Firebase integration, and other build configurations continue to work identically after the fix.

**Acceptance Criteria**:
- [ ] Property tests verify debug builds work identically before and after fix
- [ ] Property tests verify Firebase integration is preserved
- [ ] Property tests verify signing configuration is preserved
- [ ] Property tests verify build output consistency
- [ ] Property tests verify all other Gradle tasks execute the same way
- [ ] Tests are written as property-based tests using the project's testing framework
- [ ] All preservation tests pass on fixed code

**Sub-tasks**:

### 3.1 Write property test for debug build preservation

**Acceptance Criteria**:
- [ ] Property test generates multiple debug build scenarios
- [ ] For each scenario, test executes `flutter build apk --debug`
- [ ] Test verifies build completes successfully
- [ ] Test verifies APK is generated
- [ ] Test verifies debug build behavior is identical to unfixed code
- [ ] Test is annotated with: **Validates: Requirements 3.2**

### 3.2 Write property test for Firebase integration preservation

**Acceptance Criteria**:
- [ ] Property test verifies Firebase services are included in builds
- [ ] Test checks that `google-services.json` is properly processed
- [ ] Test verifies Firebase dependencies are resolved correctly
- [ ] Test verifies Firebase configuration is applied to both debug and release builds
- [ ] Test is annotated with: **Validates: Requirements 3.4**

### 3.3 Write property test for signing and build configuration preservation

**Acceptance Criteria**:
- [ ] Property test verifies signing configuration is applied correctly
- [ ] Test verifies release build signing works identically
- [ ] Test verifies build variants (debug, release, profile) all work
- [ ] Test verifies other Gradle tasks execute without side effects
- [ ] Test is annotated with: **Validates: Requirements 3.1, 3.3**

### 3.4 Run preservation tests and verify all pass

**Acceptance Criteria**:
- [ ] Execute all preservation property tests on fixed code
- [ ] All tests pass without failures
- [ ] Document test results and coverage
- [ ] Verify that no regressions were introduced by the fix

---

## Task 4: Run Full Integration Tests

**Status**: [ ] Not Started

**Objective**: Execute comprehensive integration tests to verify the fix works correctly in real build scenarios and that all build configurations function properly.

**Acceptance Criteria**:
- [ ] Release build completes successfully: `flutter build appbundle --release`
- [ ] Debug build completes successfully: `flutter build apk --debug`
- [ ] Profile build completes successfully: `flutter build apk --profile`
- [ ] Firebase integration works correctly in all builds
- [ ] Signing configuration works correctly for release builds
- [ ] Build output is valid and can be deployed
- [ ] No new errors or warnings are introduced
- [ ] Build performance is acceptable

**Sub-tasks**:

### 4.1 Execute release build integration test

**Acceptance Criteria**:
- [ ] Run `flutter build appbundle --release` from project root
- [ ] Verify build completes without errors
- [ ] Verify APK/AAB file is generated at expected location
- [ ] Verify file size is reasonable (not corrupted)
- [ ] Verify signing is applied correctly
- [ ] Document build output and timing

### 4.2 Execute debug build integration test

**Acceptance Criteria**:
- [ ] Run `flutter build apk --debug` from project root
- [ ] Verify build completes without errors
- [ ] Verify APK file is generated
- [ ] Verify debug symbols are included
- [ ] Verify build behavior is identical to pre-fix behavior
- [ ] Document build output and timing

### 4.3 Execute Firebase integration test

**Acceptance Criteria**:
- [ ] Verify `google-services.json` is properly processed in both builds
- [ ] Verify Firebase dependencies are resolved and included
- [ ] Verify Firebase configuration is applied correctly
- [ ] Verify no Firebase-related errors occur during build
- [ ] Verify Firebase services are available in the built APK/AAB

### 4.4 Verify build output and artifacts

**Acceptance Criteria**:
- [ ] Verify APK/AAB files are valid and can be inspected
- [ ] Verify manifest is correctly configured
- [ ] Verify resources are properly packaged
- [ ] Verify no build artifacts are corrupted
- [ ] Document artifact verification results

---

## Task 5: Verify Build Output and Performance

**Status**: [ ] Not Started

**Objective**: Verify that the fixed build produces correct output, maintains performance, and doesn't introduce any regressions.

**Acceptance Criteria**:
- [ ] Build output is identical to expected output (except for timestamps/build IDs)
- [ ] Build performance is acceptable (no significant slowdown)
- [ ] No new warnings or errors in build output
- [ ] State tracking configuration is correctly applied
- [ ] All build caching mechanisms work correctly
- [ ] Gradle sync completes without errors in IDE

**Sub-tasks**:

### 5.1 Verify Gradle sync and IDE integration

**Acceptance Criteria**:
- [ ] Run `./gradlew clean` to clear build cache
- [ ] Run `./gradlew sync` or equivalent IDE sync command
- [ ] Verify no unresolved references in IDE
- [ ] Verify no compilation errors in IDE
- [ ] Verify build.gradle.kts is recognized as valid Kotlin
- [ ] Document IDE integration status

### 5.2 Verify build caching and state tracking

**Acceptance Criteria**:
- [ ] Run release build twice and verify second build is faster (cached)
- [ ] Verify state tracking configuration is applied to correct tasks
- [ ] Verify build cache is being used effectively
- [ ] Verify no cache invalidation issues occur
- [ ] Document build timing and cache effectiveness

### 5.3 Verify build output consistency

**Acceptance Criteria**:
- [ ] Run release build multiple times and verify output is consistent
- [ ] Compare APK/AAB files (ignoring timestamps) and verify they're identical
- [ ] Verify manifest content is identical across builds
- [ ] Verify resource packaging is consistent
- [ ] Document output consistency verification

### 5.4 Final verification and documentation

**Acceptance Criteria**:
- [ ] All tasks completed successfully
- [ ] All acceptance criteria met
- [ ] No regressions introduced
- [ ] Build is ready for deployment
- [ ] Create summary document of all changes and verifications
- [ ] Document any performance improvements or changes

---

## Testing Framework

**Property-Based Testing Framework**: The project should use an appropriate testing framework for Gradle/Kotlin:
- **Kotlin**: Use `kotest` with property-based testing support
- **Gradle**: Use Gradle's built-in testing capabilities
- **Shell Integration**: Use process execution utilities to run `flutter build` commands

**Test Execution**:
- All tests should be executable via standard test runners
- Tests should capture and validate build output
- Tests should handle both success and failure cases
- Tests should be deterministic and repeatable

---

## Success Criteria

The bugfix is complete when:

1. ✓ Bug condition exploration test confirms the bug exists on unfixed code
2. ✓ Fix is implemented using valid Gradle API methods
3. ✓ All preservation tests pass, confirming no regressions
4. ✓ Full integration tests pass for all build configurations
5. ✓ Build output is verified and consistent
6. ✓ Release build completes successfully and can be deployed
7. ✓ Debug build continues to work identically
8. ✓ Firebase integration is preserved
9. ✓ No new errors or warnings are introduced
10. ✓ Build performance is acceptable

---

## Notes

- The fix should use the `notTracked()` method as the primary approach, with `outputs.doNotCacheIf()` as a fallback if needed
- Safe navigation operators (`?.`) should be used for all task access to handle missing tasks gracefully
- The original intent of disabling state tracking to avoid MD5 hash issues should be preserved
- All changes should be made only to `android/app/build.gradle.kts` in the `afterEvaluate` block
- No changes should be made to other build files or configurations
