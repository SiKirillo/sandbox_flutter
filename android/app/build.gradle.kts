plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.sandbox_flutter"
    // Plugins (health, notifications, permission_handler) require API 37. Flutter's default is still 36.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.example.sandbox_flutter"
        minSdk = 28
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    applicationVariants.all {
        val variant = this
        variant.outputs.map { it as com.android.build.gradle.internal.api.BaseVariantOutputImpl }.forEach { output ->
            // Получаем flavor (если есть) и тип билда
            val flavor = variant.flavorName ?: "noflavor"
            val buildType = variant.buildType.name
            val versionName = variant.versionName
            val applicationId = variant.applicationId

            val appIdSanitized = applicationId.replace(".", "-")

            // Формируем имя APK
            val outputFileName = if (flavor.contains("prod")) {
                "$appIdSanitized-prod-$buildType-$versionName.apk"
            } else {
                "$appIdSanitized-$buildType-$versionName.apk"
            }

            // Лог для отладки
            println("OutputFileName: $outputFileName")

            // Устанавливаем имя выходного файла
            output.outputFileName = outputFileName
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation(platform("com.google.firebase:firebase-bom:35.0.1"))
}