import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Cle de signature de l'APK distribue : android/key.properties et le
// fichier .jks restent hors du depot (voir README)
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.digifaz.izi_test"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.digifaz.izi_test"
        // Android 7 minimum, impose par Flutter (il reecrit toute valeur plus
        // basse) : un telephone plus ancien ne pourrait pas lancer IziAdmin
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keyProperties.getProperty("keyAlias")
            keyPassword = keyProperties.getProperty("keyPassword")
            storeFile = keyProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keyProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            // Sans cle, la release refuse de se construire plutot que de
            // partir signee avec la cle de debug
            signingConfig = signingConfigs.getByName("release")
        }
    }

    // Telephones ARM seulement (voir README) : les bibliotheques x86 des
    // plugins alourdiraient l'APK, sans moteur Flutter pour les faire tourner
    packaging {
        jniLibs {
            excludes += listOf("lib/x86/**", "lib/x86_64/**")
        }
    }
}

flutter {
    source = "../.."
}
