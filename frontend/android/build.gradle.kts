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
    val subProject = this
    val fixProject = {
        if (subProject.extensions.findByName("android") != null) {
            val android = subProject.extensions.getByName("android")
            
            // 1. Fix missing namespace
            try {
                val getNamespace = android.javaClass.getMethod("getNamespace")
                if (getNamespace.invoke(android) == null) {
                    val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                    setNamespace.invoke(android, "com.example.music_app.${subProject.name.replace("-", "_")}")
                }
            } catch (e: Exception) {}
            
            // 2. Fix disallowed 'package' attribute in AndroidManifest.xml
            val manifestFile = subProject.file("src/main/AndroidManifest.xml")
            if (manifestFile.exists()) {
                val content = manifestFile.readText()
                if (content.contains("package=")) {
                    val buildDir = subProject.layout.buildDirectory.get().asFile
                    val fixedManifestDirPath = "${buildDir.absolutePath}/intermediates/fixed-manifest"
                    val fixedManifestDir = java.io.File(fixedManifestDirPath)
                    fixedManifestDir.mkdirs()
                    val fixedManifestFile = java.io.File(fixedManifestDir, "AndroidManifest.xml")
                    
                    // Remove the package attribute
                    val newContent = content.replace(Regex("package=\"[^\"]*\""), "")
                    fixedManifestFile.writeText(newContent)
                    
                    // Tell Android to use the fixed manifest
                    try {
                        val getSourceSets = android.javaClass.getMethod("getSourceSets")
                        val sourceSets = getSourceSets.invoke(android) as Iterable<*>
                        for (ss in sourceSets) {
                            val getName = ss?.javaClass?.getMethod("getName")
                            if (getName?.invoke(ss) == "main") {
                                val getManifest = ss.javaClass.getMethod("getManifest")
                                val manifest = getManifest.invoke(ss)
                                val srcFileMethod = manifest.javaClass.getMethod("srcFile", Any::class.java)
                                srcFileMethod.invoke(manifest, fixedManifestFile)
                                break
                            }
                        }
                    } catch (e: Exception) {}
                }
            }
        }
    }
    
    if (subProject.state.executed) {
        fixProject()
    } else {
        subProject.afterEvaluate {
            fixProject()
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
