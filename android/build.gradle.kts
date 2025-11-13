// Configuración de repositorios
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Directorio de build personalizado (opcional)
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

// Limpiar
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Plugins del proyecto raíz (sin aplicar el plugin de google-services aquí)
plugins {
    id("com.google.gms.google-services") version "4.3.15" apply false
}
