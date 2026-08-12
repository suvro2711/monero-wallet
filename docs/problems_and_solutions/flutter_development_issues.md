# Pairing Android Device with Desktop for Flutter Development

## Problem
Need to connect an Android device to your desktop computer for Flutter app development and testing, either via USB or wirelessly over Wi-Fi.

## Solution

### Method 1: USB Connection (Recommended for Initial Setup)

#### Step 1: Enable Developer Options on Android Device
1. Go to **Settings > About phone**
2. Tap **Build number** 7 times
3. Developer Options will now be enabled

#### Step 2: Enable USB Debugging
1. Go to **Settings > Developer options**
2. Enable **USB debugging**

#### Step 3: Connect via USB
1. Connect your Android device to your computer using a USB cable
2. On your device, you may see a prompt asking to "Allow USB debugging" - tap **Allow**

#### Step 4: Verify Connection
Open a terminal and run:
```bash
flutter devices
```

Your device should appear in the list. If not, ensure drivers are installed (especially on Windows).

### Method 2: Wireless Debugging (Wi-Fi Connection)

**Prerequisites:** Your device must be on the same Wi-Fi network as your desktop computer.

#### Step 1: Enable Wireless Debugging
1. On your Android device, go to **Settings > Developer options**
2. Enable **Wireless debugging**
3. Note the device's IP address and port shown in the Wireless debugging screen

#### Step 2: Pair Device with Desktop
Open a terminal and run:
```bash
adb pair <device-ip-address>:<port>
```

For example:
```bash
adb pair 192.168.1.100:37171
```

You'll be prompted to enter a pairing code displayed on your device's screen.

#### Step 3: Connect to Device
After successful pairing, connect using:
```bash
adb connect <device-ip-address>:<port>
```

For example:
```bash
adb connect 192.168.1.100:37171
```

#### Step 4: Verify Wireless Connection
```bash
flutter devices
```

Your device should now appear in the list with a wireless connection indicator.

## Running Flutter App on Connected Device

Once your device is connected (either via USB or Wi-Fi), you can run your Flutter app:

```bash
cd flutter_ui
flutter run
```

Or run on a specific device:
```bash
flutter run -d <device-id>
```

## Troubleshooting

### Device Not Showing in `flutter devices`

1. **Check ADB connection:**
   ```bash
   adb devices
   ```

2. **Restart ADB server:**
   ```bash
   adb kill-server
   adb start-server
   ```

3. **Re-enable USB debugging** on your device

4. **For Windows:** Ensure proper USB drivers are installed

### Wireless Connection Keeps Dropping

- Ensure both devices remain on the same Wi-Fi network
- Keep your device screen on during development
- Disable battery optimization for ADB/Developer settings
- Try reconnecting:
  ```bash
  adb disconnect
  adb connect <device-ip-address>:<port>
  ```

### Permission Denied Errors

- Make sure you tapped "Allow" on the USB debugging prompt on your device
- Try revoking USB debugging authorizations:
  - Go to **Developer options > Revoke USB debugging authorizations**
  - Reconnect your device and allow the prompt again

### Protocol Fault Error: "couldn't read status message"

If you get an error like:
```
error: protocol fault (couldn't read status message): No error
```

This usually means the ADB daemon started but can't communicate with the device. Try these solutions:

1. **Kill and restart ADB daemon:**
   ```powershell
   adb kill-server
   adb start-server
   ```
   Then retry the pairing command:
   ```powershell
   adb pair 192.168.29.92:45293
   ```

2. **Toggle Wireless Debugging on your device:**
   - Go to **Settings > Developer options > Wireless debugging**
   - Turn it OFF
   - Wait 3 seconds
   - Turn it back ON
   - Check the new IP address and port shown on screen

3. **Make sure the IP address and port are correct:**
   - The port changes when you restart wireless debugging
   - Double-check the exact IP and port shown in **Developer options > Wireless debugging**

4. **Check for firewall issues:**
   - Windows Firewall might be blocking the connection
   - Try temporarily disabling it (or add ADB to the firewall whitelist)

5. **Update ADB to latest version:**
   - Download the latest [Android SDK Platform Tools](https://developer.android.com/tools/releases/platform-tools)
   - Replace your current platform-tools folder
   - Restart PowerShell

6. **Restart both devices:**
   - Restart your Android device
   - Restart your computer (or at minimum restart PowerShell)
   - Try pairing again

## Benefits of Each Method

### USB Connection
- ✅ More stable connection
- ✅ Faster data transfer
- ✅ Better for initial setup
- ❌ Requires physical cable
- ❌ Less mobility during testing

### Wi-Fi Connection
- ✅ No cable needed
- ✅ More freedom to move around
- ✅ Great for UI/UX testing
- ❌ Slightly slower
- ❌ Can be affected by network issues
- ❌ Requires same Wi-Fi network

## Additional Notes

- The IP address and port may change when you reconnect to Wi-Fi
- You can have multiple devices connected simultaneously
- Wireless debugging is available on Android 11 and higher
- For older Android versions, use `adb tcpip` method instead

### Flutter `print()` / `debugPrint()` Not Showing in Terminal (Wireless Debugging)

When running a Flutter app on a wirelessly connected Android device, `print()` and `debugPrint()` statements may not appear in the `flutter run` terminal.

**Solution:** Open a **separate terminal** and run:

```powershell
flutter logs
```

This captures all device logs in real-time. Keep that terminal open while using the app — all `print()` and `debugPrint()` output will appear there.

**Alternative:** Use `adb logcat` to filter for Flutter logs:

```powershell
adb logcat -s flutter
```

**Tip:** Use `debugPrint()` (from `package:flutter/foundation.dart`) instead of `print()` — it throttles output to avoid dropped messages on Android.
