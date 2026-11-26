// Versions live in gradle/libs.versions.toml. AGP 9 compiles Kotlin itself (built-in Kotlin);
// the Kotlin plugin is declared here only to pin the Kotlin version the Compose compiler matches.
plugins {
    alias(libs.plugins.android.library) apply false
    alias(libs.plugins.android.application) apply false
    alias(libs.plugins.kotlin.android) apply false
    alias(libs.plugins.kotlin.compose) apply false
    alias(libs.plugins.roborazzi) apply false
}
