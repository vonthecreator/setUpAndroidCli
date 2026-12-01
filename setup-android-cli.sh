#!/bin/bash
set -e

# 1. Install Java (JDK 21 is recommended for modern Android Gradle builds) and utilities
sudo apt-get update
sudo apt-get install -y openjdk-25-jdk wget unzip curl gradle scrcpy entr pidcat

# 2. Define SDK paths
export ANDROID_HOME="$HOME/Android/Sdk"
mkdir -p "$ANDROID_HOME/cmdline-tools"

# 3. Fetch the latest Linux Command-Line Tools URL from Google's repository page
CMDLINE_URL=$(curl -s https://android.com | grep -oE 'https://dl\.google\.com/android/repository/commandlinetools-linux-[0-9]+_latest\.zip' | head -n 1)

echo "Downloading Command-Line Tools from $CMDLINE_URL..."
wget -q "$CMDLINE_URL" -O /tmp/cmdline-tools.zip

# 4. Extract and arrange into the exact folder structure sdkmanager expects
unzip -q /tmp/cmdline-tools.zip -d /tmp/cmdline-extract
mv /tmp/cmdline-extract/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
rm -rf /tmp/cmdline-tools.zip /tmp/cmdline-extract

# 5. Add Android environment variables to ~/.bashrc if not already present
if ! grep -q "ANDROID_HOME" "$HOME/.bashrc"; then
    cat << 'EOF' >> "$HOME/.bashrc"

# Android CLI Environment
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
EOF
fi

export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

# 6. Accept SDK licenses and install core build packages (API 35)
yes | sdkmanager --licenses > /dev/null
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"

echo "Setup complete! Run 'source ~/.bashrc' to load your new PATH."
