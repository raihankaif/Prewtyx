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

    // Redirect deprecated getDefaultProguardFile("proguard-android.txt") in
    // third-party Android library plugins (e.g. flutter_inappwebview_android)
    // for AGP 9.x compatibility without modifying Pub Cache.
    plugins.withId("com.android.library") {
        val androidExt = extensions.findByName("android") ?: return@withId
        val getDefaultProguard = androidExt.javaClass.getMethod(
            "getDefaultProguardFile",
            String::class.java,
        )
        val buildTypes = androidExt.javaClass.getMethod("getBuildTypes")
            .invoke(androidExt) as? NamedDomainObjectContainer<*>
        buildTypes?.configureEach {
            val extAware =
                this as? org.gradle.api.plugins.ExtensionAware ?: return@configureEach
            extAware.extensions.extraProperties.set(
                "getDefaultProguardFile",
                object : groovy.lang.Closure<Any?>(this, this) {
                    @Suppress("unused")
                    fun doCall(name: String): Any? {
                        val safeName = if (name == "proguard-android.txt") {
                            "proguard-android-optimize.txt"
                        } else {
                            name
                        }
                        return getDefaultProguard.invoke(androidExt, safeName)
                    }
                },
            )
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
