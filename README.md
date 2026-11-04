# blure Android Offline IDE

This repository packages the blure JavaScript IDE as an Android WebView app. No PHP execution or internet permission is included.

## Build from GitHub
Upload all project files preserving the folder structure, including `.github/workflows/build-apk.yml`, then open **Actions → Build blure Android APK**. Every push to `main` triggers a debug build. Download the **blure-debug-apk** artifact after the build completes.

This is a prototype. APK build and device functionality have not yet been verified. Debug APKs are for testing and are not suitable for public releases. Local project storage is WebView storage; export projects for backup.

Gradle wrapper is not included; the GitHub runner uses its installed Gradle. If Gradle/AGP compatibility fails, pin a compatible Gradle version in the workflow.
