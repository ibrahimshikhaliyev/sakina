plugins {
    id("com.android.application")
}

android {
    namespace = "app.zikrreminder"
    compileSdk = 36

    defaultConfig {
        applicationId = "app.zikrreminder"
        minSdk = 29 // Android 10
        targetSdk = 36
        versionCode = 6
        versionName = "2.3"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
