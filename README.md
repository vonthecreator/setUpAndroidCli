# setUpAnroidCli



#### How to Run:
chmod +x setup-android-cli.sh
./setup-android-cli.sh
source ~/.zshrc


#### HOw to generate new andoroid APP
./new-android-app.sh MyApp com.example.myapp




1. Generate the project folder
./new-android-app.sh MyApp com.example.myapp
cd MyApp


2. Compile your first APK
./gradlew assembleDebug


3. Install it on a connected Android phone (with USB Debugging enabled):
adb install -r app/build/outputs/apk/debug/app-debug.apk


