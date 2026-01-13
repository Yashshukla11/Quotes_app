# 📲 How to Install the APK

## 📦 APK Location

Your release APK is ready at:
```
build/app/outputs/flutter-apk/app-release.apk
```

**Size:** 59.4 MB

## 🔧 Installation Methods

### Method 1: USB Cable (Recommended)

1. **Enable USB Debugging** on your Android device:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings → Developer Options
   - Enable "USB Debugging"

2. **Connect your device** via USB cable

3. **Install via ADB:**
   ```bash
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```

   Or use Flutter:
   ```bash
   flutter install
   ```

### Method 2: Transfer & Install

1. **Copy APK to your device:**
   - Via USB: Copy `app-release.apk` to Downloads folder
   - Via Email: Email the APK to yourself
   - Via Cloud: Upload to Drive/Dropbox and download on device
   - Via AirDrop: If using Mac/iPhone nearby

2. **Install on device:**
   - Open file manager
   - Navigate to where you saved the APK
   - Tap on `app-release.apk`
   - You may see "Install from Unknown Sources" warning
   - Tap "Settings" and enable "Allow from this source"
   - Go back and tap "Install"
   - Wait for installation to complete
   - Tap "Open" to launch the app

### Method 3: QR Code Share (Advanced)

1. **Create a local server:**
   ```bash
   cd build/app/outputs/flutter-apk
   python3 -m http.server 8000
   ```

2. **Get your local IP:**
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```

3. **Access from phone:**
   - On phone browser, go to: `http://YOUR_IP:8000`
   - Download and install the APK

## ⚠️ Security Warning

When installing, you'll see:
> "This type of file can harm your device"

This is normal for APKs not from Play Store. This APK is safe (you built it!).

## 🔓 Enable Unknown Sources

### Android 8.0+ (Oreo and newer)
1. Tap "Settings" when prompted
2. Enable "Allow from this source"
3. Go back and install

### Android 7.1 and older
1. Go to Settings → Security
2. Enable "Unknown Sources"
3. Install the APK

## ✅ Verify Installation

After installing, you should see:
- App icon: "Daily Quote" on your home screen or app drawer
- App name: "Daily Quote"
- Package: com.quotesapp.quotes_app

## 🎯 First Launch

When you first open the app:

1. **Onboarding screen** will appear (for new users)
2. **Sign up** or **Login**
   - Email/Password
   - Or "Continue with Google"
3. **Allow permissions** if prompted (for notifications, etc.)
4. **Start using the app!**

## 🔧 Troubleshooting

### "App not installed"
- **Solution:** Uninstall any previous version first
  ```bash
  adb uninstall com.quotesapp.quotes_app
  ```
  Then try installing again

### "Parse Error"
- **Solution:** APK may be corrupted. Re-download/re-copy the file

### "Insufficient Storage"
- **Solution:** Free up at least 100 MB of space on your device

### "Installation blocked"
- **Solution:** Check if "Install Unknown Apps" is enabled for your file manager

### App crashes on launch
- **Solution:** 
  1. Check if device is Android 6.0 (API 23) or higher
  2. Clear app data and restart
  3. Reinstall the app

## 📱 System Requirements

- **Android Version:** 6.0 (Marshmallow) or higher
- **Storage:** ~100 MB free space
- **RAM:** 2 GB recommended
- **Internet:** Required for Firebase and AI features

## 🔄 Updating the App

To update to a new version:

1. **Build new APK:**
   ```bash
   flutter build apk --release
   ```

2. **Install over existing:**
   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

   The `-r` flag replaces the existing app while keeping user data.

## 🗑️ Uninstalling

### From Device
1. Long press app icon
2. Drag to "Uninstall"
3. Confirm

### Via ADB
```bash
adb uninstall com.quotesapp.quotes_app
```

## 📊 App Permissions

The app requires these permissions:
- **Internet** - To fetch quotes and sync data
- **Network State** - To check connectivity
- (No camera, location, or sensitive permissions needed!)

## 🚀 Quick Commands Reference

```bash
# Install APK
adb install build/app/outputs/flutter-apk/app-release.apk

# Install and replace existing
adb install -r build/app/outputs/flutter-apk/app-release.apk

# Uninstall app
adb uninstall com.quotesapp.quotes_app

# Check if app is installed
adb shell pm list packages | grep quotes

# Launch app after install
adb shell am start -n com.quotesapp.quotes_app/.MainActivity

# View app logs
adb logcat | grep Flutter
```

## ✅ Installation Success!

Once installed, you can:
- ✅ Get daily inspirational quotes
- ✅ Browse 8 quote categories
- ✅ Get AI-powered personalized suggestions
- ✅ Save favorite quotes
- ✅ Sign in with Google or Email
- ✅ Toggle dark mode
- ✅ Customize font size
- ✅ Share quotes with friends

Enjoy your Daily Quote app! 🎉
