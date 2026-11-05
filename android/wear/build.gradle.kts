plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.zebraguardians.zebra_guardian.wear"
    compileSdk = 36

    defaultConfig {
        // Same applicationId as the phone app: this module is the
        // wearable half of the same app, bundled into the phone APK
        // through the wearApp dependency in the app module.
        applicationId = "com.zebraguardians.zebra_guardian"
        minSdk = 26
        targetSdk = 36
        versionCode = 14
        versionName = "1.1.0"
    }


    // Demo builds (2026-11-04): same flavors and suffixes as the
    // app module, so the embedded wearable APK carries the same
    // package name as the phone flavor it ships inside.
    flavorDimensions += "mode"

    productFlavors {
        create("production") {
            dimension = "mode"
        }
        create("demoPublic") {
            dimension = "mode"
            applicationIdSuffix = ".demo"
        }
        create("demoPrivate") {
            dimension = "mode"
            applicationIdSuffix = ".privatedemo"
        }
    }
    buildTypes {
        release {
            // An embedded wearable APK must carry the same signature
            // as the phone app or the watch refuses it. The phone app
            // signs release with the debug key for now, so the wear
            // module does the same.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
        }
        debug {
            isMinifyEnabled = false
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }
}

dependencies {
    implementation("androidx.wear.tiles:tiles:1.2.0")
    implementation("androidx.wear.protolayout:protolayout:1.0.0")
    implementation("androidx.wear.protolayout:protolayout-material:1.0.0")
    implementation(
        "androidx.wear.watchface:watchface-complications-data-source-ktx:1.2.1"
    )
    implementation("com.google.android.gms:play-services-wearable:18.1.0")
    implementation("com.google.guava:guava:32.1.2-android")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0")
    implementation(
        "org.jetbrains.kotlinx:kotlinx-coroutines-play-services:1.9.0"
    )
}
