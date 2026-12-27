import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseKeyPropertiesFile = rootProject.file("key.properties")
val releaseKeyProperties = Properties().apply {
    if (releaseKeyPropertiesFile.exists()) {
        releaseKeyPropertiesFile.inputStream().use(::load)
    }
}

android {
    namespace = "dev.datawatch.datawatch"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "dev.datawatch.datawatch"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (releaseKeyPropertiesFile.exists()) {
                val storePath = releaseKeyProperties.getProperty("storeFile")
                if (!storePath.isNullOrBlank()) {
                    storeFile = file(storePath)
                }
                storePassword = releaseKeyProperties.getProperty("storePassword")
                keyAlias = releaseKeyProperties.getProperty("keyAlias")
                keyPassword = releaseKeyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

tasks.configureEach {
    if (
        name == "validateSigningRelease" ||
        name == "packageRelease" ||
        name == "bundleRelease"
    ) {
        doFirst {
            val requiredProperties = listOf(
                "storeFile",
                "storePassword",
                "keyAlias",
                "keyPassword",
            )
            val missingProperties = requiredProperties.filter {
                releaseKeyProperties.getProperty(it).isNullOrBlank()
            }
            val storePath = releaseKeyProperties.getProperty("storeFile")
            val storeExists = !storePath.isNullOrBlank() && file(storePath).isFile
            require(releaseKeyPropertiesFile.isFile && missingProperties.isEmpty() && storeExists) {
                "Release signing is not configured. Follow docs/ANDROID_RELEASE.md; " +
                    "keep android/key.properties and the keystore private."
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

dependencies {
    // NotificationCompat for the monitoring foreground service.
    implementation("androidx.core:core-ktx:1.15.0")
}
