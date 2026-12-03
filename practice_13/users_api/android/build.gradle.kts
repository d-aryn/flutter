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
// permission_handler_android 14.x says `compileSdk = 37`, which AGP resolves to
// the hash "android-37"; current SDK managers install it as "android-37.0".
// Point Android library plugins that ask for 37 at the installed platform.
subprojects {
    if (project.state.executed) return@subprojects
    afterEvaluate {
        extensions.findByType<com.android.build.api.dsl.LibraryExtension>()?.let { android ->
            if (android.compileSdk == 37) {
                android.compileSdk { version = release(37) { minorApiLevel = 0 } }
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
