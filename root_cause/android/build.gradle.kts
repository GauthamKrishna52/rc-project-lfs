plugins {
    // These plugins are applied to the root project.
    id("com.android.application") apply false
    // --- FIX: Version number removed to resolve the Kotlin conflict ---
    id("org.jetbrains.kotlin.android") apply false
    id("com.google.gms.google-services") version "4.4.1" apply false
}

tasks.register("clean", Delete::class) {
    delete(rootProject.buildDir)
}

