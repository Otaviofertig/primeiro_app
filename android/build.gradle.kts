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

// Workaround: package:jni 1.0.1 nao aplica o plugin Kotlin quando o AGP e >= 9
// (ele assume android.builtInKotlin=true), mas o bloco `kotlin { }` do build dele
// continua la, quebrando a avaliacao do projeto. Aplicamos o KGP manualmente,
// logo apos o AGP entrar no modulo.
subprojects {
    if (name == "jni") {
        plugins.withId("com.android.library") {
            plugins.apply("org.jetbrains.kotlin.android")
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
