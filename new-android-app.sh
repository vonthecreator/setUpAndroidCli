#!/bin/bash
set -e

APP_NAME="${1:-MyApp}"
PKG_NAME="${2:-com.xyzlabs.myapp}"
PKG_PATH=$(echo "$PKG_NAME" | tr '.' '/')

if [ -d "$APP_NAME" ]; then
    echo "Error: Directory '$APP_NAME' already exists."
    exit 1
fi

mkdir -p "$APP_NAME/app/src/main/java/$PKG_PATH"
mkdir -p "$APP_NAME/app/src/main/res/values"
cd "$APP_NAME"

# 1. Link to local Android SDK
echo "sdk.dir=$HOME/Android/Sdk" > local.properties

# 2. Project .gitignore
cat << 'EOF' > .gitignore
*.apk
*.aab
.gradle/
build/
app/build/
local.properties
*.hprof
.DS_Store
EOF

# 3. Root settings.gradle.kts
cat << EOF > settings.gradle.kts
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "$APP_NAME"
include(":app")
EOF

# 4. Root build.gradle.kts (AGP 8.7.3 + Kotlin 2.0.21 + Compose Compiler)
cat << 'EOF' > build.gradle.kts
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.0.21" apply false
}
EOF

# 5. Locked Java 21 + 8GB Pixelbook RAM & CPU limits
cat << 'EOF' > gradle.properties
android.useAndroidX=true
kotlin.code.style=official
org.gradle.java.home=/usr/lib/jvm/java-21-openjdk-amd64

# Cap Gradle & Kotlin compiler RAM so ChromeOS/Debian never freezes
org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -XX:+HeapDumpOnOutOfMemoryError
kotlin.daemon.jvm.options=-Xmx1024m

# Speed up builds without spawning excessive parallel threads on dual-core CPUs
org.gradle.daemon=true
org.gradle.caching=true
org.gradle.parallel=false
org.gradle.workers.max=2
EOF

# 6. App module build.gradle.kts (API 36 + Jetpack Compose + ViewModel)
cat << EOF > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}

android {
    namespace = "$PKG_NAME"
    compileSdk = 36

    defaultConfig {
        applicationId = "$PKG_NAME"
        minSdk = 24
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
    }

    buildFeatures {
        compose = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }
    kotlinOptions {
        jvmTarget = "21"
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("androidx.activity:activity-compose:1.9.3")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.7")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.8.7")

    implementation(platform("androidx.compose:compose-bom:2024.12.01"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-graphics")
    implementation("androidx.compose.material3:material3")
}
EOF

# 7. AndroidManifest.xml (Base64-decoded to guarantee zero copy-paste XML namespace corruption)
echo "PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4KPG1hbmlmZXN0IHhtbG5zOmFuZHJvaWQ9Imh0dHA6Ly9zY2hlbWFzLmFuZHJvaWQuY29tL2Fway9yZXMvYW5kcm9pZCI+CiAgICA8YXBwbGljYXRpb24KICAgICAgICBhbmRyb2lkOmxhYmVsPSJfX0FQUF9OQU1FX18iCiAgICAgICAgYW5kcm9pZDp0aGVtZT0iQGFuZHJvaWQ6c3R5bGUvVGhlbWUuTWF0ZXJpYWwuTGlnaHQuTm9BY3Rpb25CYXIiPgogICAgICAgIDxhY3Rpdml0eQogICAgICAgICAgICBhbmRyb2lkOm5hbWU9Ii5NYWluQWN0aXZpdHkiCiAgICAgICAgICAgIGFuZHJvaWQ6ZXhwb3J0ZWQ9InRydWUiPgogICAgICAgICAgICA8aW50ZW50LWZpbHRlcj4KICAgICAgICAgICAgICAgIDxhY3Rpb24gYW5kcm9pZDpuYW1lPSJhbmRyb2lkLmludGVudC5hY3Rpb24uTUFJTiIgLz4KICAgICAgICAgICAgICAgIDxjYXRlZ29yeSBhbmRyb2lkOm5hbWU9ImFuZHJvaWQuaW50ZW50LmNhdGVnb3J5LkxBVU5DSEVSIiAvPgogICAgICAgICAgICA8L2ludGVudC1maWx0ZXI+CiAgICAgICAgPC9hY3Rpdml0eT4KICAgIDwvYXBwbGljYXRpb24+CjwvbWFuaWZlc3Q+Cg==" | base64 -d > app/src/main/AndroidManifest.xml
sed -i "s/__APP_NAME__/$APP_NAME/g" app/src/main/AndroidManifest.xml

# 8. Starter ViewModel (Business Logic)
cat << EOF > "app/src/main/java/$PKG_PATH/MainViewModel.kt"
package $PKG_NAME

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

data class MainUiState(
    val count: Int = 0
)

class MainViewModel : ViewModel() {
    private val _uiState = MutableStateFlow(MainUiState())
    val uiState: StateFlow<MainUiState> = _uiState.asStateFlow()

    fun increment() {
        _uiState.update { it.copy(count = it.count + 1) }
    }
}
EOF

# 9. Starter Jetpack Compose MainActivity (UI)
cat << EOF > "app/src/main/java/$PKG_PATH/MainActivity.kt"
package $PKG_NAME

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle

class MainActivity : ComponentActivity() {
    private val viewModel: MainViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize()) {
                    AppScreen(viewModel)
                }
            }
        }
    }
}

@Composable
fun AppScreen(viewModel: MainViewModel) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(24.dp),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Text(
            text = "$APP_NAME",
            style = MaterialTheme.typography.headlineMedium
        )
        Spacer(modifier = Modifier.height(16.dp))
        Text(
            text = "Count: \${state.count}",
            style = MaterialTheme.typography.titleLarge
        )
        Spacer(modifier = Modifier.height(16.dp))
        Button(onClick = { viewModel.increment() }) {
            Text("Increment")
        }
    }
}
EOF

# 10. Per-Project Daily Runner Script (dev.sh)
cat << EOF > dev.sh
#!/bin/bash
set -e

PKG="$PKG_NAME"
ACTIVITY="\$PKG/.MainActivity"

case "\$1" in
    run)
        ./gradlew installDebug
        adb shell am start -n "\$ACTIVITY"
        ;;
    build)
        ./gradlew assembleDebug
        ;;
    watch)
        if ! command -v entr &> /dev/null; then
            echo "Install entr first: sudo apt-get install -y entr"
            exit 1
        fi
        echo "Watching Kotlin files for changes (Ctrl+C to stop)..."
        find app/src -name "*.kt" | entr -s "./gradlew installDebug && adb shell am start -n \$ACTIVITY"
        ;;
    log)
        if command -v pidcat &> /dev/null; then
            pidcat "\$PKG"
        else
            PID=\$(adb shell pidof -s "\$PKG" || true)
            if [ -z "\$PID" ]; then
                echo "App not running yet. Showing all error logs..."
                adb logcat *:E
            else
                adb logcat --pid="\$PID"
            fi
        fi
        ;;
    mirror)
        scrcpy --turn-screen-off --stay-awake
        ;;
    stop)
        ./gradlew --stop
        echo "Gradle daemons stopped (RAM freed)."
        ;;
    *)
        echo "XYZ Labs Daily Runner for $APP_NAME (\$PKG)"
        echo "Usage: ./dev.sh {run|build|watch|log|mirror|stop}"
        echo "  run     - Compile, install APK, and launch app on device"
        echo "  build   - Compile debug APK only"
        echo "  watch   - Auto-build, install, and relaunch whenever a .kt file saves"
        echo "  log     - Stream filtered logs for this app"
        echo "  mirror  - Mirror connected Android phone screen via scrcpy"
        echo "  stop    - Stop background Gradle daemons to free RAM"
        exit 1
        ;;
esac
EOF
chmod +x dev.sh

# 11. Generate Gradle Wrapper
if command -v gradle &> /dev/null; then
    gradle wrapper --gradle-version 8.10.2
else
    echo "Warning: 'gradle' not found globally. Run 'sudo apt-get install -y gradle' and 'gradle wrapper --gradle-version 8.10.2'."
fi

echo ""
echo "XYZ Labs project '$APP_NAME' created!"
echo "Next steps:"
echo "  cd $APP_NAME"
echo "  ./dev.sh run"
