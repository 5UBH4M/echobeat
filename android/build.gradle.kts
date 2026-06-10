allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

subprojects {
    plugins.withId("com.android.library") {
        val androidExtension = extensions.findByName("android") ?: return@withId
        val compileSdkSetter =
            androidExtension.javaClass.methods.find {
                it.name == "setCompileSdk" && it.parameterCount == 1
            }
        if (compileSdkSetter != null) {
            compileSdkSetter.invoke(androidExtension, 36)
        } else {
            androidExtension.javaClass.methods
                .find { it.name == "compileSdkVersion" && it.parameterCount == 1 }
                ?.invoke(androidExtension, 36)
        }

        val getNamespace = androidExtension.javaClass.methods.find {
            it.name == "getNamespace" && it.parameterCount == 0
        } ?: return@withId
        val currentNamespace = getNamespace.invoke(androidExtension) as? String

        if (!currentNamespace.isNullOrBlank()) {
            return@withId
        }

        val manifestFile = project.file("src/main/AndroidManifest.xml")
        if (!manifestFile.exists()) {
            return@withId
        }

        val manifestPackage =
            Regex("""package\s*=\s*"([^"]+)"""")
                .find(manifestFile.readText())
                ?.groupValues
                ?.getOrNull(1)

        if (manifestPackage.isNullOrBlank()) {
            return@withId
        }

        androidExtension.javaClass.methods
            .find { it.name == "setNamespace" && it.parameterCount == 1 }
            ?.invoke(androidExtension, manifestPackage)
    }
}

subprojects {
    if (name == "on_audio_query_android") {
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinJvmCompile>().configureEach {
            compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
