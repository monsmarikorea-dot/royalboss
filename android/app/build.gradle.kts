plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.gameboss.royalboss"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.gameboss.royalboss"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // 고정 서명 키: CI가 저장소 Secrets(ANDROID_KEYSTORE_B64·ANDROID_KEY_PASSWORD)로 임시 파일을 만들어 넘긴다.
    // 키 파일·비밀번호는 저장소·로그·아티팩트에 남기지 않는다. 없으면(로컬 개발) debug 키로 서명.
    val rbKeystore = System.getenv("RB_KEYSTORE_PATH")?.takeIf { it.isNotEmpty() && file(it).exists() }
    val rbKeyPassword = System.getenv("RB_KEY_PASSWORD") ?: ""
    signingConfigs {
        if (rbKeystore != null) {
            create("rbRelease") {
                storeFile = file(rbKeystore)
                storePassword = rbKeyPassword
                keyAlias = System.getenv("RB_KEY_ALIAS")?.takeIf { it.isNotEmpty() } ?: "royalboss"
                keyPassword = rbKeyPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (rbKeystore != null) signingConfigs.getByName("rbRelease") else signingConfigs.getByName("debug")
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
