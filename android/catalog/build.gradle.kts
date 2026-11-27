plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
}

android {
    namespace = "com.playlog.catalog"
    compileSdk = 37

    defaultConfig {
        applicationId = "com.playlog.catalog"
        minSdk = 24
        targetSdk = 37
        versionCode = 1
        versionName = "0.1"
    }

    buildFeatures { compose = true }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // java.time (the calendar's LocalDate) on API 24 and 25.
        isCoreLibraryDesugaringEnabled = true
    }
}

dependencies {
    coreLibraryDesugaring(libs.desugar.jdk.libs)
    implementation(project(":playlog-ui"))
    implementation(libs.activity.compose)
    debugImplementation(libs.compose.ui.tooling)
}
