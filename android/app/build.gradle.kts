plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.observaciones_del_cielo_do"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.observaciones_del_cielo_do"

        // Requerido por Record 6.x y otros plugins recientes
        minSdk = flutter.minSdkVersion

        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}

/* 🟦 FIX PARA PLUGINS QUE NO TIENEN namespace
   Esto corrige el error:

   “Namespace not specified. Specify a namespace in the module's build file”

   Se ejecuta en TODOS los subproyectos (plugins).
*/
subprojects {
    afterEvaluate {
        val androidExt = project.extensions.findByName("android")

        // Si el plugin tiene bloque android
        if (androidExt is com.android.build.gradle.BaseExtension) {
            try {
                // Si el plugin NO tiene namespace, lo creamos automáticamente
                val currentNamespace = androidExt.namespace
                if (currentNamespace == null) {
                    androidExt.namespace = "com.generated.${project.name}"
                }
            } catch (_: Exception) {
                // Algunos plugins ignoran el namespace, lo dejamos pasar
            }
        }
    }
}

