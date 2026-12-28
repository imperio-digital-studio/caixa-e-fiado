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

// file_picker antigo compila contra android-34, mas uma dependencia dele
// exige compileSdk 36+: forca 36 nos modulos de biblioteca (via reflexao,
// sem depender da classe do AGP neste arquivo).
subprojects {
    val fixCompileSdk = {
        val android = extensions.findByName("android")
        if (android != null) {
            try {
                android.javaClass
                    .getMethod("setCompileSdk", Integer::class.java)
                    .invoke(android, 36)
            } catch (e: Exception) {
                // modulo sem compileSdk ajustavel: segue como esta
            }
        }
    }
    if (state.executed) fixCompileSdk() else afterEvaluate { fixCompileSdk() }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
