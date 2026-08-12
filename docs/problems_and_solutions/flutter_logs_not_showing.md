# Flutter Logs Not Showing in Terminal (Wireless Debugging)

## Problem

When running a Flutter app on a **wirelessly connected Android device**, `print()` and `debugPrint()` statements do not appear in the `flutter run` terminal. The app runs fine and displays output in the UI, but nothing is logged to the desktop terminal.

## Cause

Over wireless ADB connections, the standard output stream from the device may not be fully forwarded to the `flutter run` console. This is a known limitation with wireless debugging.

## Solution

Open a **separate terminal** and run:

```powershell
flutter logs
```

This captures all device logs in real-time. Keep that terminal open while using the app — all `print()` and `debugPrint()` output will appear there.

## Alternative: Using ADB Logcat

You can also use `adb logcat` to filter for Flutter logs:

```powershell
adb logcat -s flutter
```

This shows only Flutter-related log messages from the device.

## Best Practice

Use `debugPrint()` (from `package:flutter/foundation.dart`) instead of `print()`:

```dart
import 'package:flutter/foundation.dart';

debugPrint('=== NFC Card Scanned ===');
debugPrint('Tag Data: $tagJson');
```

`debugPrint()` throttles output to avoid dropped messages on Android, making it more reliable than `print()`.

## Summary

| Method | Command | Notes |
|--------|---------|-------|
| Flutter Logs | `flutter logs` | Best option, runs in separate terminal |
| ADB Logcat | `adb logcat -s flutter` | Filters for Flutter output only |
| `debugPrint()` | Use in code | More reliable than `print()` |
