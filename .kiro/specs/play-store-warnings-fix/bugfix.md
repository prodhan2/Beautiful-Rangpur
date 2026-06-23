# Bugfix Requirements Document

## Introduction

The Beautiful Rangpur Flutter Android app (version 2.0.4, release 1007) has three Google Play Store warnings that must be resolved before the next release. These warnings span two categories: a technical quality issue related to a deprecated SDK (`play-services-safetynet`), and two user experience issues related to improper edge-to-edge display configuration. Left unresolved, these warnings may result in Play Store policy enforcement or degraded user experience on Android 15+ devices.

---

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN the app is built and submitted to Google Play Store THEN the system flags a critical note for using `play-services-safetynet`, a deprecated Google Play Services SDK that has been replaced by the `play-integrity` API.

1.2 WHEN the app runs on Android 15 (API 35) devices THEN the system does not properly enforce edge-to-edge display, causing the app UI to potentially be obscured by system bars for some users.

1.3 WHEN the app is built targeting API 35 THEN the system uses deprecated APIs or parameters for edge-to-edge display configuration (e.g., `WindowCompat.setDecorFitsSystemWindows` or legacy `android:windowTranslucentStatus`/`android:windowTranslucentNavigation` flags), triggering a Play Store user experience warning.

### Expected Behavior (Correct)

2.1 WHEN the app is built and submitted to Google Play Store THEN the system SHALL not flag any deprecated SDK warnings related to `play-services-safetynet`, because the app no longer depends on it (directly or transitively via `firebase_app_check` or other Firebase/Google dependencies that pull it in).

2.2 WHEN the app runs on Android 15 (API 35) devices THEN the system SHALL properly display the app edge-to-edge, with the Flutter UI rendering behind system bars and handling insets correctly, so all users see a consistent full-screen experience.

2.3 WHEN the app is built targeting API 35 THEN the system SHALL use only current, non-deprecated APIs for edge-to-edge configuration (e.g., `WindowCompat` with `enableEdgeToEdge()` or the `android:windowOptOutEdgeToEdgeEnforcement` attribute where appropriate), so no deprecated-API warnings appear in the Play Store.

### Unchanged Behavior (Regression Prevention)

3.1 WHEN the app runs on Android versions below API 35 THEN the system SHALL CONTINUE TO display the UI correctly without layout shifts or system bar overlap.

3.2 WHEN the user launches the app THEN the system SHALL CONTINUE TO show the splash screen and transition to the Flutter UI without visual regressions.

3.3 WHEN Firebase services (Auth, Firestore, Messaging, App Check, etc.) are used at runtime THEN the system SHALL CONTINUE TO function correctly after any dependency changes made to remove `play-services-safetynet`.

3.4 WHEN the app handles soft keyboard input (e.g., `windowSoftInputMode="adjustResize"`) THEN the system SHALL CONTINUE TO resize the Flutter layout correctly so input fields are not obscured.

3.5 WHEN the app runs in dark mode THEN the system SHALL CONTINUE TO apply the correct dark launch theme and background color without visual regressions.

---

## Bug Condition Derivation

**Bug Condition Function — Deprecated SafetyNet SDK:**
```pascal
FUNCTION isBugCondition_SafetyNet(X)
  INPUT: X of type GradleDependencyGraph
  OUTPUT: boolean

  RETURN X contains "play-services-safetynet" (directly or transitively)
END FUNCTION
```

**Property: Fix Checking — SafetyNet Removal:**
```pascal
FOR ALL X WHERE isBugCondition_SafetyNet(X) DO
  result ← buildAndSubmit'(X)
  ASSERT result does NOT contain Play Store warning "play-services-safetynet deprecated SDK"
END FOR
```

---

**Bug Condition Function — Edge-to-Edge Display:**
```pascal
FUNCTION isBugCondition_EdgeToEdge(X)
  INPUT: X of type AndroidAppConfig
  OUTPUT: boolean

  RETURN X.targetSdk >= 35
    AND (X lacks enableEdgeToEdge() call OR X uses deprecated window flags for edge-to-edge)
END FUNCTION
```

**Property: Fix Checking — Edge-to-Edge:**
```pascal
FOR ALL X WHERE isBugCondition_EdgeToEdge(X) DO
  result ← runOnDevice'(X, apiLevel = 35)
  ASSERT result.edgeToEdgeDisplayed = true
    AND result.playStoreWarnings does NOT contain "edge-to-edge" warnings
END FOR
```

**Preservation Goal:**
```pascal
// Property: Preservation Checking
FOR ALL X WHERE NOT isBugCondition_SafetyNet(X) AND NOT isBugCondition_EdgeToEdge(X) DO
  ASSERT F(X) = F'(X)  // All existing runtime behavior is unchanged
END FOR
```
