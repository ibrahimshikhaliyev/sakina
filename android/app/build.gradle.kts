import java.util.Properties

plugins {
    id("com.android.application")
}

// The release key, for the APKs you upload to Huawei AppGallery and Samsung Galaxy Store. Its path and passwords
// live in android/keystore.properties, which git ignores (see docs/PUBLISHING.md). Without that file the release
// build is simply unsigned: that is how F-Droid builds it, and F-Droid signs it with its own key.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("keystore.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "app.zikrreminder"
    compileSdk = 36

    defaultConfig {
        applicationId = "app.zikrreminder"
        minSdk = 29 // Android 10
        targetSdk = 36
        versionCode = 7
        versionName = "3.0"
    }

    signingConfigs {
        if (keystoreProperties.isNotEmpty()) {
            create("release") {
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfigs.findByName("release")?.let { signingConfig = it }
        }
    }

    // No Google-encrypted list of libraries inside the APK: F-Droid rejects APKs that carry it, and the app has
    // no libraries to list anyway.
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
