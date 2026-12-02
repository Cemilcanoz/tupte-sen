import java.util.Properties

plugins {
    id("com.android.application")
    // gradle.properties'te android.builtInKotlin=false: aşağıdaki kotlin { } bloğu ve MainActivity.kt için gerekli.
    // Bu satır olmadan eski Flutter sürümlerinde (ör. 3.41) derleme "Unresolved reference 'compilerOptions'" ile düşer.
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Upload key: android/key.properties (commit EDİLMEZ, .gitignore'da). Şablon: release/key.properties.example
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

fun keystoreValue(name: String): String =
    keystoreProperties.getProperty(name)?.takeIf { it.isNotBlank() }
        ?: throw GradleException(
            "android/key.properties içinde '$name' eksik. Şablon: release/key.properties.example"
        )

android {
    namespace = "io.github.cemilcanoz.tupte_sen"
    // Play hedef API zorunluluğu (2026): API 36. Her sürümden önce Play Console'da teyit et.
    // Ekipte eski Flutter sürümü olan olursa düşmesin diye sabitlendi (bkz. release/CHECKLIST.md).
    compileSdk = maxOf(flutter.compileSdkVersion, 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // DEĞİŞTİRME: yayından sonra değiştirilemez (CLAUDE.md › Play politikası).
        applicationId = "io.github.cemilcanoz.tupte_sen"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreValue("keyAlias")
                keyPassword = keystoreValue("keyPassword")
                storeFile = file(keystoreValue("storeFile"))
                storePassword = keystoreValue("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // key.properties varsa upload key ile imzalar (Play'e yüklenecek AAB).
            // Yoksa debug anahtarıyla imzalar: `flutter run --release` ekipte çalışsın diye.
            // Debug imzalı AAB'yi Play Console kabul etmez, yanlışlıkla yüklenemez.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
