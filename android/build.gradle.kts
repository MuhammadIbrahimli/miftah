allprojects {
    repositories {
        google()
        mavenCentral()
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

// Плагин whisper_cpp_flutter_plus задаёт abiFilters arm64 + armeabi-v7a.
// 32-битная сборка ggml падает, поэтому native-библиотеки — только arm64-v8a.
subprojects {
    pluginManager.withPlugin("com.android.library") {
        afterEvaluate {
            val android = extensions.findByName("android") ?: return@afterEvaluate
            try {
                val defaultConfig =
                    android.javaClass.getMethod("getDefaultConfig").invoke(android)
                val ndk = defaultConfig.javaClass.getMethod("getNdk").invoke(defaultConfig)
                @Suppress("UNCHECKED_CAST")
                val abiFilters =
                    ndk.javaClass.getMethod("getAbiFilters").invoke(ndk) as MutableSet<String>
                abiFilters.clear()
                abiFilters.add("arm64-v8a")
            } catch (_: ReflectiveOperationException) {
                // Другой Android DSL.
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
