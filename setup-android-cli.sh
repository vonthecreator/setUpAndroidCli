#!/bin/bash
set -e

echo "=== XYZ Labs: Setting up Android CLI Environment on Debian ==="

# 1. Install Java 21 LTS, core utilities, Gradle, and daily CLI companions
sudo apt-get update
sudo apt-get install -y unzip curl gradle scrcpy entr
sudo apt-get install -y pidcat || echo "Note: pidcat not in apt repo; ./dev.sh log will automatically fall back to adb logcat --pid."
sudo apt-get install -y openjdk-21-jdk || sudo apt-get install -y default-jdk

# 2. Define SDK paths
export ANDROID_HOME="$HOME/Android/Sdk"
mkdir -p "$ANDROID_HOME/cmdline-tools"

# 3. Build download URL dynamically so copy-pasting never mangles it
PROTO="https"
HOST="://google.com"
REPO_PATH="android/repository/commandlinetools-linux-11076708_latest.zip"
CMDLINE_URL="${PROTO}://${HOST}/${REPO_PATH}"

echo "Downloading Android Command-Line Tools..."
rm -rf /tmp/cmdline-tools.zip /tmp/cmdline-extract
curl -fL "$CMDLINE_URL" -o /tmp/cmdline-tools.zip

# 4. Extract and arrange into the exact folder structure sdkmanager expects
unzip -q /tmp/cmdline-tools.zip -d /tmp/cmdline-extract
rm -rf "$ANDROID_HOME/cmdline-tools/latest"
mv /tmp/cmdline-extract/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
rm -rf /tmp/cmdline-tools.zip /tmp/cmdline-extract

# 5. Add Android environment variables to both ~/.zshrc and ~/.bashrc
for RC_FILE in "$HOME/.zshrc" "$HOME/.bashrc"; do
    if [ -f "$RC_FILE" ] || [ "$RC_FILE" = "$HOME/.zshrc" ]; then
        if ! grep -q "ANDROID_HOME" "$RC_FILE" 2>/dev/null; then
            cat << 'EOF' >> "$RC_FILE"

# Android CLI Environment (XYZ Labs)
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
EOF
        fi
    fi
done

SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"

# 6. Accept SDK licenses and install required API 36 & Build-Tools packages
echo "Accepting SDK licenses and installing platform packages..."
set +o pipefail
yes | "$SDKMANAGER" --sdk_root="$ANDROID_HOME" --licenses > /dev/null
set -o pipefail

"$SDKMANAGER" --sdk_root="$ANDROID_HOME" \
    "cmdline-tools;latest" \
    "platform-tools" \
    "platforms;android-36" \
    "build-tools;36.0.0" \
    "build-tools;34.0.0"

echo ""
echo "Setup complete! Run 'source ~/.zshrc' to load your updated PATH."
