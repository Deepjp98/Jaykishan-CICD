import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (local, git-ignored) or ANDROID_* env vars (CI).
// Falls back to the debug key when neither is set, unless ANDROID_REQUIRE_RELEASE_SIGNING=true.
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
fun signingValue(prop: String, env: String): String? =
    (keyProps.getProperty(prop) ?: System.getenv(env))?.takeIf { it.isNotBlank() }

val releaseStoreFile = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")
val releaseStorePassword = signingValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
val releaseKeyAlias = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
val releaseKeyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
val hasReleaseSigning = listOf(releaseStoreFile, releaseStorePassword, releaseKeyAlias, releaseKeyPassword).all { it != null }
if (!hasReleaseSigning && System.getenv("ANDROID_REQUIRE_RELEASE_SIGNING") == "true") {
    throw GradleException("Release signing required but keystore settings are incomplete.")
}

// Flavor config comes from <project root>/.env.<flavor> (same files Dart reads via --dart-define-from-file).
fun loadEnv(flavor: String): Map<String, String> {
    val f = rootProject.projectDir.parentFile.resolve(".env.$flavor")
    // Only the flavor being built has its .env file in CI (see .github/actions/write-env);
    // the others fall back to placeholders so Gradle can still configure all flavors.
    if (!f.exists()) {
        logger.warn("Env file missing: ${f.path} (flavor '$flavor' uses placeholder values)")
        return mapOf(
            "ANDROID_APPLICATION_ID" to "com.example.missing_env.$flavor",
            "APP_NAME" to "Missing .env.$flavor",
        )
    }
    return f.readLines()
        .map { it.trim() }
        .filter { it.isNotEmpty() && !it.startsWith("#") && it.contains("=") }
        .associate { it.substringBefore("=").trim() to it.substringAfter("=").trim().trim('"') }
}

android {
    namespace = "com.example.jaykishan_cicd"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // applicationId / app name are set per flavor below (from .env.<flavor>).
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        resValues = true
    }

    flavorDimensions += "env"
    productFlavors {
        listOf("dev", "uat", "prod").forEach { name ->
            create(name) {
                dimension = "env"
                val env = loadEnv(name)
                applicationId = env.getValue("ANDROID_APPLICATION_ID")
                resValue("string", "app_name", env.getValue("APP_NAME"))
            }
        }
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(releaseStoreFile!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // Debug key only when no release keystore is configured (local runs / validation).
            signingConfig = signingConfigs.getByName(if (hasReleaseSigning) "release" else "debug")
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
