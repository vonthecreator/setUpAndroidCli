# setUpAndroidCli

A lightweight, headless workflow for developing, compiling, and deploying Android apps (API 36) from the Debian Linux command line—without Android Studio. Tuned specifically for 8 GB RAM machines (such as a 2017 Pixelbook running Crostini/Debian).

---

## 1. Environment Setup (`setup-android-cli.sh`)

Installs and configures the Android SDK toolchain on Debian:
* **JDK:** Installs `openjdk-21-jdk` (required by modern Android Gradle builds).
* **SDK Tools:** Downloads Google's standalone Command-Line Tools directly into `~/Android/Sdk/cmdline-tools/latest`.
* **Core Packages:** Automatically accepts SDK licenses and installs `platform-tools` (`adb`), `platforms;android-36`, `build-tools;36.0.0`, and `build-tools;34.0.0`.
* **Shell Environment:** Appends `ANDROID_HOME` and SDK binary paths to both `~/.zshrc` and `~/.bashrc`.

### How to Run
```bash
chmod +x setup-android-cli.sh
./setup-android-cli.sh
source ~/.zshrc
```

*(Optional)* Install `gradle` globally once so the project generator can bootstrap the Gradle wrapper:
```bash
sudo apt-get install -y gradle
```

---

## 2. Project Generator (`new-android-app.sh`)

Scaffolds a complete, self-contained Kotlin Android project targeting **Android API 36** (`minSdk = 24`) with long-term version locks and low-RAM optimizations:
* **Java 21 Lock:** Pins `org.gradle.java.home=/usr/lib/jvm/java-21-openjdk-amd64` in `gradle.properties` so system Java updates won't break builds.
* **8 GB RAM Tuning:** Caps Gradle (`1536m`) and Kotlin compiler (`1024m`) heap sizes and limits worker threads (`workers.max=2`) to prevent out-of-memory freezes.
* **Project Structure:** Generates `settings.gradle.kts`, `build.gradle.kts`, `app/build.gradle.kts`, `AndroidManifest.xml`, a starter `MainActivity.kt`, and the Gradle wrapper (`8.10.2`).

### How to Generate a New Android App
```bash
chmod +x new-android-app.sh
./new-android-app.sh MyApp com.example.myapp
```

---

## 3. Build & Deploy Workflow

1. **Generate and enter the project folder:**
   ```bash
   ./new-android-app.sh MyApp com.example.myapp
   cd MyApp
   ```

2. **Compile your first APK:**
   ```bash
   ./gradlew assembleDebug
   ```
   *Output:* `app/build/outputs/apk/debug/app-debug.apk`

3. **Install it on a connected Android phone (with USB Debugging enabled):**
   ```bash
   adb install -r app/build/outputs/apk/debug/app-debug.apk
   ```
   *(Shortcut to compile and install in one step: `./gradlew installDebug`)*

---

## 4. Recommended CLI Companions (Low-RAM Friendly)

* **Mirror phone screen (replaces heavy emulator):**
  ```bash
  sudo apt-get install -y scrcpy
  scrcpy --turn-screen-off --stay-awake
  ```
* **Filter live app logs:**
  ```bash
  sudo apt-get install -y pidcat
  pidcat com.example.myapp
  ```
* **Auto-build and deploy on file save:**
  ```bash
  sudo apt-get install -y entr
  find app/src -name "*.kt" | entr ./gradlew installDebug
  ```
