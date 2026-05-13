plugins {
    id("com.google.gms.google-services") version "4.4.2" apply false
}

import java.io.File
import com.android.build.gradle.BaseExtension

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.android.tools.build:gradle:8.11.1")
    }
}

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
            val android = project.extensions.getByName("android") as com.android.build.gradle.BaseExtension
            
            // 1. Fix missing namespace
            if (android.namespace == null) {
                android.namespace = "com.example.music_app.${project.name.replace("-", "_")}"
            }
            
            // 2. Fix disallowed 'package' attribute in AndroidManifest.xml
            val manifestFile = project.file("src/main/AndroidManifest.xml")
            if (manifestFile.exists()) {
                val content = manifestFile.readText()
                if (content.contains("package=")) {
                    val buildDir = project.layout.buildDirectory.get().asFile
                    val fixedManifestDir = java.io.File(buildDir, "intermediates/fixed-manifest")
                    fixedManifestDir.mkdirs()
                    val fixedManifestFile = java.io.File(fixedManifestDir, "AndroidManifest.xml")
                    
                    // Remove the package attribute
                    val newContent = content.replace(Regex("package=\"[^\"]*\""), "")
                    fixedManifestFile.writeText(newContent)
                    
                    // Tell Android to use the fixed manifest
                    android.sourceSets.getByName("main").manifest.srcFile(fixedManifestFile)
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
