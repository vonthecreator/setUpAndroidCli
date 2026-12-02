# setUpAndroidCli

**XYZ Labs** headless Android development stack for Debian Linux (tuned for 8 GB RAM machines such as a 2017 Pixelbook running Crostini). Build, deploy, mirror, and debug modern **Kotlin + Jetpack Compose** apps targeting **Android API 36** directly from the terminal—without Android Studio.

---

## 1. Environment Setup (`setup-android-cli.sh`)

Installs and configures the complete Android CLI toolchain:
* **JDK 21 LTS:** Installs `openjdk-21-jdk` for Android Gradle builds.
* **Android SDK (Copy-Paste Safe):** Assembles the Google repository URL dynamically at runtime so clipboard auto-linkers cannot corrupt the download link, installs Command-Line Tools into `~/Android/Sdk/cmdline-tools/latest`, accepts all licenses, and installs `platform-tools` (`adb`), `platforms;android-36`, `build-tools;36.0.0`, and `build-tools;34.0.0`.
* **Daily CLI Tooling:** Installs `gradle`, `scrcpy` (low-RAM phone mirroring), `entr` (auto-rebuild on save), and `pidcat` (filtered app logs, with automatic fallback to `adb logcat --pid`).
* **Shell Environment:** Appends `ANDROID_HOME` and SDK binary paths to both `~/.zshrc` and `~/.bashrc`.

### How to Run
```bash
chmod +x setup-android-cli.sh
./setup-android-cli.sh
source ~/.zshrc
```

---

## 2. Project Generator (`new-android-app.sh`)

Scaffolds a complete, self-contained **Kotlin + Jetpack Compose + Material 3 + ViewModel** project targeting **Android API 36** (`minSdk = 24`):
* **Java 21 Lock:** Pins `org.gradle.java.home=/usr/lib/jvm/java-21-openjdk-amd64` in `gradle.properties` so system Java updates won't break builds.
* **8 GB RAM Tuning:** Caps Gradle (`1536m`) and Kotlin compiler (`1024m`) heap sizes and limits worker threads (`workers.max=2`) to prevent out-of-memory freezes.
* **Manifest Merger Protection:** Generates `AndroidManifest.xml` via Base64 decoding before injecting the app name, guaranteeing pure ASCII bytes and preventing copy-paste corruption of `xmlns:android` namespace attributes.
* **Starter Architecture:** Generates `MainViewModel.kt` (business logic via `StateFlow`) and `MainActivity.kt` (declarative Compose UI) plus a `.gitignore` and Gradle wrapper (`8.10.2`).
* **Built-In Task Runner (`./dev.sh`):** Generates a daily-driver control script inside every new project folder.

### How to Generate a New Android App
```bash
chmod +x new-android-app.sh
./new-android-app.sh MyApp com.xyzlabs.myapp
cd MyApp
```

---

## 3. Daily App Workflow (`./dev.sh`)

Inside any generated project folder, use `./dev.sh` to manage your build, deploy, and debug loop (ensure **USB Debugging** is enabled on your connected Android device):

| Command | Action |
| :--- | :--- |
| `./dev.sh run` | Compiles debug APK, installs it via `adb`, and launches `MainActivity` on your phone. |
| `./dev.sh build` | Compiles `app/build/outputs/apk/debug/app-debug.apk` without installing. |
| `./dev.sh watch` | Watches `app/src/**/*.kt` via `entr` and auto-rebuilds + relaunches on every file save. |
| `./dev.sh log` | Streams color-coded, filtered logs strictly for your app's package name. |
| `./dev.sh mirror` | Mirrors your phone screen to your desktop via `scrcpy` with the phone screen turned off. |
| `./dev.sh stop` | Stops background Gradle daemons to immediately reclaim RAM when finished coding. |

---

## 4. End-to-End Verification

Run this smoke test after setting up a new environment to confirm SDK paths, Gradle wrapper generation, Manifest merging, and Compose compilation all succeed:

```bash
chmod +x setup-android-cli.sh new-android-app.sh
./new-android-app.sh TestComposeApp com.xyzlabs.testcompose
cd TestComposeApp && ./dev.sh build
```

Once `BUILD SUCCESSFUL` appears, clean up the temporary test folder before committing:

```bash
cd .. && rm -rf TestComposeApp
```
