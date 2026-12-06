import java.io.FileInputStream
import java.util.Properties

import org.gradle.api.Action
import org.gradle.api.execution.TaskExecutionGraph

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

// Fail closed (2026-12-05, code-review H1): a production release
// build without android/key.properties used to silently sign with
// the public debug key. The guard below aborts any production
// release packaging task when the upload key is missing, unless
// the build explicitly opts in with -PallowDebugSigning (tester
// builds; see build-v27.ps1). Demo flavors keep the debug fallback
// by design — they are sideloaded test builds, never store builds.
// The check runs when the task graph is ready, so it fires before
// any work happens and only when a production release is actually
// being packaged (plain `gradlew build` included). The explicit
// Action object (rather than a lambda) is required: the Kotlin DSL
// resolves the Closure overload of whenReady otherwise.
gradle.taskGraph.whenReady(
    object : Action<TaskExecutionGraph> {
        override fun execute(graph: TaskExecutionGraph) {
            val packagingProductionRelease = graph.allTasks.any { task ->
                task.name.contains("Production", ignoreCase = true) &&
                    task.name.contains("Release", ignoreCase = true)
            }
            if (packagingProductionRelease &&
                !keystorePropertiesFile.exists() &&
                !project.hasProperty("allowDebugSigning")
            ) {
                throw GradleException(
                    "Production release build requires android/key.properties " +
                        "(the upload key). It is missing, so this build would " +
                        "silently sign with the public debug key. Either restore " +
                        "key.properties, or pass -PallowDebugSigning to sign this " +
                        "tester build with the debug key on purpose.",
                )
            }
        }
    },
)

android {
    namespace = "com.zebraguardians.zebra_guardian"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.zebraguardians.zebra_guardian"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

    }


    // Demo builds (2026-11-04, demo-build-spec.md): two demo flavors
    // beside production. Production keeps the shipped applicationId;
    // the demos get suffixes so all three install side by side in
    // separate sandboxes.
    flavorDimensions += "mode"

    productFlavors {
        create("production") {
            dimension = "mode"
        }
        create("demoPublic") {
            dimension = "mode"
            applicationIdSuffix = ".demo"
            versionNameSuffix = "-demo"
        }
        create("demoPrivate") {
            dimension = "mode"
            applicationIdSuffix = ".privatedemo"
            versionNameSuffix = "-privatedemo"
        }
    }
    // Zebra Guardian (v17): the sideloaded release APK is built with
    // the gradle property zgArm64Only set in android/gradle.properties
    // (the build script sets it for the APK build and removes it
    // before the AAB build). Plugin AARs ship their .so files for
    // every ABI, and neither --target-platform nor ndk abiFilters
    // filters AAR-provided libraries in this AGP version, so without
    // these packaging excludes the arm64 artifact carries ~28 MB of
    // dead armeabi-v7a/x86_64 libraries. The property is never set
    // for the AAB build, so the store bundle keeps every ABI.
    if (project.hasProperty("zgArm64Only")) {
        packaging {
            jniLibs {
                excludes += listOf(
                    "lib/armeabi-v7a/**",
                    "lib/x86_64/**",
                    "lib/x86/**",
                )
            }
        }
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Upload key when android/key.properties exists (Play builds);
            // debug keys otherwise so `flutter run --release` still works.
            // A production release without the key file is refused by the
            // fail-closed guard above (H1) unless -PallowDebugSigning is
            // passed; the fallback below survives only for the demo
            // flavors and explicit tester builds.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // AGP 9 removed the wearApp embedding configuration; the :wear module now ships as a standalone Wear OS app.
    implementation("com.google.android.gms:play-services-wearable:18.1.0")
}