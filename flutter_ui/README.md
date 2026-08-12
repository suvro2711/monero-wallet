# flutter_ui

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:



# Flutter UI - Quick Start Guide

This guide explains how to start the Flutter UI from any location in your terminal.

## Android Studio & Device Setup

To develop and run Flutter apps on Android devices, you need to install Android Studio and connect your device:

### 1. Install Android Studio
- Download and install [Android Studio](https://developer.android.com/studio) for your platform.
- During installation, ensure you install the Android SDK and Android Virtual Device (AVD) Manager.
- After installation, open Android Studio and run the **Flutter Doctor** command to check for any missing dependencies:
	```sh
	flutter doctor
	```
- Follow any instructions to complete the setup (e.g., accepting Android licenses):
	```sh
	flutter doctor --android-licenses
	```

### 2. Connect Your Android Device
- Enable **Developer Options** and **USB Debugging** on your Android device:
	- Go to **Settings > About phone** and tap **Build number** 7 times to enable Developer Options.
	- Go to **Settings > Developer options** and enable **USB debugging**.
- Connect your device to your computer via USB.
- In a terminal, verify your device is detected:
	```sh
	flutter devices
	```
- Your device should appear in the list. If not, ensure drivers are installed (especially on Windows).

**Tip:** If you want to connect your Android device over Wi-Fi (instead of USB), you can use the following command after enabling wireless debugging in Developer Options:

```sh
adb pair <device-ip-address>
```
Replace `<device-ip-address>` with your device's actual IP address (shown in Developer Options > Wireless debugging).

You can now run the Flutter app directly on your connected Android device using `flutter run`.

## Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and added to your PATH
- Dart SDK (usually included with Flutter)
- All project dependencies installed (see below)

## Steps to Start the Flutter UI

1. **Open a Terminal**
	 - You can use Command Prompt, PowerShell, or any terminal of your choice.

2. **Navigate to the Flutter UI Directory**
	 - You can start the UI from any location by specifying the full path to the `flutter_ui` directory.
	 - Example (replace the path with your actual path):
     
		 On Windows:
		 ```sh
		 cd d:\Personal\monero\monero_wallet\flutter_ui
		 ```
		 On macOS/Linux:
		 ```sh
		 cd /path/to/monero_wallet/flutter_ui
		 ```

3. **Get Dependencies**
	 - Run the following command to fetch all required packages:
		 ```sh
		 flutter pub get
		 ```

4. **Run the Flutter App**
	 - To start the app on your connected device or emulator, run:
		 ```sh
		 flutter run
		 ```
	 - To run on a specific platform (e.g., web):
		 ```sh
		 flutter run -d chrome
		 ```

## Additional Tips
- Make sure your device/emulator is running if you want to launch on mobile.
- For more commands, see the [Flutter documentation](https://docs.flutter.dev/reference/flutter-cli).

---

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
