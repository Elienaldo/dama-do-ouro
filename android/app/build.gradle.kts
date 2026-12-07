import com.google.gms.googleservices.GoogleServicesPlugin.MissingGoogleServicesStrategy
import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

googleServices {
    // O json fica fora do git. WARN deixa o build seguir até a tela sem Firebase.
    missingGoogleServicesStrategy = MissingGoogleServicesStrategy.WARN
}

val keyPropertiesPath = System.getenv("DAMA_KEY_PROPERTIES")?.takeIf { it.isNotBlank() }
    ?: "${System.getProperty("user.home")}/.dama-do-ouro/key.properties"
val keyPropertiesFile = File(keyPropertiesPath)
val keyProperties = Properties()
val temChaveRelease = keyPropertiesFile.isFile
if (temChaveRelease) {
    keyPropertiesFile.inputStream().use { keyProperties.load(it) }
}

android {
    namespace = "app.damadoouro.dama_do_ouro"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.damadoouro.dama_do_ouro"
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (temChaveRelease) {
            create("release") {
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
                storePassword = keyProperties.getProperty("storePassword")
                storeFile = keyProperties.getProperty("storeFile")?.let { caminho ->
                    val arquivo = File(caminho)
                    if (arquivo.isAbsolute) arquivo else File(keyPropertiesFile.parentFile, caminho)
                }
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (temChaveRelease) {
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
