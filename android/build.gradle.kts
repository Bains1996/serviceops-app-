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

    afterEvaluate {
        try {
            val androidExtension = extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)
                ?: extensions.findByType(com.android.build.api.dsl.ApplicationExtension::class.java)
            androidExtension?.compileSdk?.let {
                if (it < 36) {
                    androidExtension.compileSdk = 36
                }
            }
        } catch (_: Exception) {}
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
