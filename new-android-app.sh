#!/bin/bash
set -e

APP_NAME="${1:-MyApp}"
PKG_NAME="${2:-com.example.myapp}"
PKG_PATH=$(echo "$PKG_NAME" | tr '.' '/')

mkdir -p "$APP_NAME/app/src/main/java/$PKG_PATH"
mkdir -p "$APP_NAME/app/src/main/res/values"
cd "$APP_NAME"

# 1. Link to your local SDK
echo "sdk.dir=$HOME/Android/Sdk" > local.properties

# 2. Root settings & build files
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

cat << 'EOF' > build.gradle.kts
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}
EOF


cat << 'EOF' > gradle.properties
android.useAndroidX=true
kotlin.code.style=official
org.gradle.java.home=/usr/lib/jvm/java-21-openjdk-amd64
EOF


# 3. App module build configuration (API 36)
cat << EOF > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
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
    implementation("androidx.appcompat:appcompat:1.7.0")
}
EOF

# 4. AndroidManifest.xml
cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://android.com">
    <application
        android:label="My App"
        android:theme="@style/Theme.AppCompat.Light.DarkActionBar">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

# 5. Minimal Kotlin MainActivity
cat << EOF > "app/src/main/java/$PKG_PATH/MainActivity.kt"
package $PKG_NAME

import android.os.Bundle
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val textView = TextView(this).apply {
            text = "Hello from CLI Android!"
            textSize = 24f
            setPadding(48, 48, 48, 48)
        }
        setContentView(textView)
    }
}
EOF

# 6. Generate Gradle Wrapper (requires 'gradle' installed via apt, or copy gradlew from an existing project)
if command -v gradle &> /dev/null; then
    gradle wrapper --gradle-version 8.10.2
fi

echo "Created $APP_NAME! Run 'cd $APP_NAME && ./gradlew assembleDebug' to build."
