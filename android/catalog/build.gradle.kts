plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
}

android {
    namespace = "com.playlog.catalog"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.playlog.catalog"
        minSdk = 24
        targetSdk = 36
        versionCode = 1
        versionName = "0.1"
    }

    buildFeatures { compose = true }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    implementation(project(":playlog-ui"))
    implementation(libs.activity.compose)
    debugImplementation(libs.compose.ui.tooling)
}
