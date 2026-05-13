plugins {
    id("com.google.gms.google-services") version "4.4.2" apply false
}

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.android.tools.build:gradle:8.1.0")
    }
}

import java.io.File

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

subprojects {
    afterEvaluate { project ->
        if (project.extensions.findByName("android") != null) {
            val android = project.extensions.getByName("android")
            
            // 1. Fix missing namespace using reflection to be safe about classpath
            try {
                val getNamespace = android.javaClass.getMethod("getNamespace")
                if (getNamespace.invoke(android) == null) {
                    val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                    setNamespace.invoke(android, "com.example.music_app.${project.name.replace("-", "_")}")
                }
            } catch (e: Exception) {}
            
            // 2. Fix disallowed 'package' attribute in AndroidManifest.xml
            val manifestFile = project.file("src/main/AndroidManifest.xml")
            if (manifestFile.exists()) {
                val content = manifestFile.readText()
                if (content.contains("package=")) {
                    val buildDir = project.layout.buildDirectory.get().asFile
                    val fixedManifestDir = File(buildDir, "intermediates/fixed-manifest")
                    fixedManifestDir.mkdirs()
                    val fixedManifestFile = File(fixedManifestDir, "AndroidManifest.xml")
                    
                    // Remove the package attribute
                    val newContent = content.replace(Regex("package=\"[^\"]*\""), "")
                    fixedManifestFile.writeText(newContent)
                    
                    // Tell Android to use the fixed manifest
                    try {
                        val getSourceSets = android.javaClass.getMethod("getSourceSets")
                        val sourceSets = getSourceSets.invoke(android) as NamedDomainObjectContainer<*>
                        val main = sourceSets.getByName("main")
                        val getManifest = main.javaClass.getMethod("getManifest")
                        val manifest = getManifest.invoke(main)
                        val srcFileMethod = manifest.javaClass.getMethod("srcFile", Any::class.java)
                        srcFileMethod.invoke(manifest, fixedManifestFile)
                    } catch (e: Exception) {}
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
