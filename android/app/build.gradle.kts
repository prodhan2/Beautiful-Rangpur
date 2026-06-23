import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load key.properties
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        load(FileInputStream(keystorePropertiesFile))
    }
}

android {
    namespace = "com.butterflydevs.rangpur"
    compileSdk = 36  // Required by latest plugins (desktop_webview_auth, file_saver, etc.)
    ndkVersion = "27.3.13750724"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.butterflydevs.rangpur"
        minSdk = flutter.minSdkVersion  // Android 5.0+ (covers 99%+ devices)
        targetSdk = 35  // Android 15 (required by Google Play 2026)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    splits {
        abi {
            isEnable = true
            reset()
            include("arm64-v8a", "armeabi-v7a", "x86_64")
            isUniversalApk = true  // also generate a universal APK
        }
    }

    signingConfigs {
        create("release") {
            val alias = keystoreProperties["keyAlias"] as? String
            val password = keystoreProperties["keyPassword"] as? String
            val file = keystoreProperties["storeFile"] as? String
            val storePass = keystoreProperties["storePassword"] as? String

            if (alias != null && password != null && file != null && storePass != null) {
                keyAlias = alias
                keyPassword = password
                
                // Try to find the keystore file in android/app or the project root
                val keystoreFile = rootProject.file("app/$file")
                val rootKeystoreFile = rootProject.file("../$file")
                
                if (keystoreFile.exists()) {
                    storeFile = keystoreFile
                } else if (rootKeystoreFile.exists()) {
                    storeFile = rootKeystoreFile
                } else {
                    // Fallback to the original logic if neither exists, 
                    // which will likely cause a build error later but is safer than leaving it null
                    storeFile = keystoreFile
                }
                
                storePassword = storePass
            }
        }
    }

    buildTypes {
        getByName("release") {
            val signingConfigRelease = signingConfigs.getByName("release")
            if (signingConfigRelease.storeFile != null) {
                signingConfig = signingConfigRelease
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        getByName("debug") {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    packagingOptions {
        exclude("META-INF/proguard/androidx-*.pro")
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("androidx.core:core-splashscreen:1.0.1")
    // Play Integrity replaces deprecated SafetyNet
    implementation("com.google.android.play:integrity:1.4.0")
    // In-App Update
    implementation("com.google.android.play:app-update:2.1.0")
    implementation("com.google.android.play:app-update-ktx:2.1.0")
}

configurations.all {
    // Force-exclude the deprecated SafetyNet SDK to fix Play Console warning
    exclude(group = "com.google.android.gms", module = "play-services-safetynet")
}

// Disable state tracking for problematic tasks to avoid MD5 hash issues
afterEvaluate {
    tasks.findByName("copyFlutterAssetsRelease")?.doNotTrackState("Disabling state tracking for Flutter assets")
    tasks.findByName("lintVitalAnalyzeRelease")?.doNotTrackState("Disabling state tracking for lint vital")
    tasks.findByName("lintAnalyzeRelease")?.doNotTrackState("Disabling state tracking for lint analyze")
}
